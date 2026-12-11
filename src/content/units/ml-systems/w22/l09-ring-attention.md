---
course: "ml-systems"
week: 22
kind: "lesson"
order: 9
title: "Ring attention and when it hides communication"
minutes: 9
summary: "How does ring attention split one long sequence across devices exactly, and how long must each device's block be for the transfers to hide behind compute?"
covers:
  - "How ring attention passes KV blocks and accumulates with online softmax"
  - "Deriving the overlap condition n/P ≥ (h_kv/h) × F/BW"
  - "Choosing between pass-KV and pass-Q, and balancing causal work"
chapters:
  - { t: "0:00", title: "Why tensor parallelism does not cut the n² work" }
  - { t: "1:10", title: "Ring attention step by step" }
  - { t: "3:00", title: "Deriving the overlap condition" }
  - { t: "5:00", title: "Numbers: RDMA versus NVLink, 128K versus 4K" }
  - { t: "6:40", title: "Pass-KV or pass-Q, and causal load balance" }
  - { t: "8:20", title: "Recap" }
recap:
  - "Context parallelism splits tokens across devices; tensor parallelism splits heads and hidden dimensions and does not reduce the n² work per head."
  - "Ring attention passes KV blocks around a ring of P devices and accumulates with FlashAttention's online-softmax rescaling, so the result is exact."
  - "Transfers hide behind compute when each device's block satisfies n/P ≥ (h_kv/h) × F/BW: about 2,500 tokens for Qwen3-8B over a 50 GB/s link and about 280 over NVLink."
  - "Pass-KV suits full prefills; pass-Q suits short follow-ups on a long cached context, where the queries are the small side."
  - "Causal masks unbalance a naive split; striped or zigzag assignment of chunks fixes it."
---

Everything so far ran on one device. [Lesson 22.2](../l02-the-long-context-cost-model/) showed that a 128K-token prefill holds an H100 for about 15 seconds, and a 1M-token context does not even fit. When one device cannot hold the KV or finish the prefill fast enough, split the sequence across devices. This lesson builds the main tool, ring attention, and derives exactly when it is efficient.

## Split tokens, not heads

Tensor parallelism ([Week 25](../../w25/)) splits heads and hidden dimensions across devices. Each device still computes attention over all n tokens for its heads, so the n² work per head does not shrink, and every device still holds KV for the full length. Context parallelism (also called sequence parallelism) splits **tokens** instead.

## Ring attention step by step

Ring attention (Liu, Zaharia and Abbeel, 2023) arranges P devices in a ring. Give each device a contiguous block of n/P tokens: their queries, keys and values. Attention for a device's local queries needs every KV block, so the blocks travel.

1. Each device starts with its own KV block and computes blockwise attention between its queries and that block.
2. At the same time, it sends that KV block to its neighbour and receives the next block from the other side.
3. It computes attention between its queries and the block it just received, and accumulates the result with the online-softmax rescaling of FlashAttention (running maximum, running normaliser, rescaled partial output).
4. After P steps, every device has seen every KV block, and its output is the exact attention for its queries.

If computing one block pair takes longer than transferring one KV block, the transfers are hidden behind compute and the method is exact at no extra cost.

## When does the ring hide communication?

We need the two times for one step and one layer. Let F be the effective compute rate of a device (FLOP/s) and BW the link bandwidth (B/s).

- **Bytes moved**: one KV block, (n/P) tokens × 2 (K and V) × h<sub>kv</sub> × d<sub>h</sub> × 2 bytes = 4·(n/P)·h<sub>kv</sub>·d<sub>h</sub> bytes.
- **FLOPs on it**: a full (non-causal) block pair costs QK<sup>T</sup> plus AV, 2 × 2·(n/P)²·h·d<sub>h</sub> = 4·(n/P)²·h·d<sub>h</sub> FLOPs.

Communication is hidden when compute time is at least transfer time:

<div class="formula">4 (n/P)<sup>2</sup> h d<sub>h</sub> / F ≥ 4 (n/P) h<sub>kv</sub> d<sub>h</sub> / BW &nbsp;⇒&nbsp; n/P ≥ (h<sub>kv</sub>/h) × F / BW</div>

Read it as: the block must be long enough that its quadratic compute outgrows its linear size. GQA helps directly through h<sub>kv</sub>/h: fewer KV heads mean less to send for the same compute.

<div class="keyidea">Ring attention is exact and its compute grows with the square of the block while its traffic grows linearly, so it scales well once each device holds more than (h<sub>kv</sub>/h) × F/BW tokens, and poorly below that.</div>

## Numbers: two links, two prompt lengths

Inputs: Qwen3-8B (h<sub>kv</sub>/h = 8/32 = 1/4), F = 500 TFLOPS effective per GPU (an estimate, about half of H100 dense BF16).

| Link | BW | Minimum block n/P |
|---|---|---|
| Inter-node RDMA, 400 Gb/s | 50 GB/s | 1/4 × 5×10<sup>14</sup> / 5×10<sup>10</sup> = 2,500 tokens |
| NVLink | about 450 GB/s | 1/4 × 5×10<sup>14</sup> / 4.5×10<sup>11</sup> ≈ 280 tokens |

Now apply it to an 8-device ring over RDMA:

- **128K-token prompt**: blocks of 16,384 tokens. Per step and layer, the 67 MB KV block takes 1.3 ms to send while the block pair takes 8.8 ms to compute. Fully hidden.
- **4K-token prompt**: blocks of 512 tokens. The transfer takes about 42 µs and the compute about 9 µs. The ring is about five times communication-bound.

So context parallelism scales well for long prefills and poorly for short ones. That matches Meta's context-parallelism paper (Yang et al., MLSys 2025): near-linear scaling to 128 H100s over both RDMA and TCP, a 128K-token prefill in 3.8 seconds, and the 1M-token result from Lesson 22.2.

## Pass-KV or pass-Q?

The ring can move either side of attention. Per token and layer for Qwen3-8B, queries take h·d<sub>h</sub>·2 = 8,192 B and KV takes 2·h<sub>kv</sub>·d<sub>h</sub>·2 = 4,096 B, so GQA makes passing KV cheaper per token. But what matters is how many tokens each side has.

- **Pass-KV** for a full prefill: queries and keys cover the same n tokens, and KV is the smaller side.
- **Pass-Q** when most of the context is already cached and only a few new tokens are being prefilled, such as a follow-up turn. Then the new queries are a tiny set while the cached KV is huge, so rotating the queries (and returning partial outputs of the same size) moves far less data.

Meta's paper uses exactly this split. [Exercise 22.3](../ex03-ring-attention-block-size/) works the numbers for a 2,000-token follow-up on a 1M-token conversation.

## Causal load balance

Causal masks make naive ring partitioning unbalanced. With contiguous blocks, the device holding the first block has almost nothing to compute (its queries see only early keys), while the device holding the last block does the most work. Every step waits for the slowest device.

The fix is to cut the sequence into more chunks than devices and deal them out so that every device gets a mix of early and late positions. In a zigzag assignment, cut into 2P chunks and give device i chunks i and 2P − 1 − i; with P = 8, device 0 gets chunks 0 and 15. Striped assignment interleaves single tokens or small groups. Either way, each device's causal work becomes nearly equal.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2310.01889v3">Ring Attention with Blockwise Transformers for Near-Infinite Context</a> (Liu, Zaharia, Abbeel, 2023): passing KV blocks around a ring while computing, exact and overlapped.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2411.01783">Context Parallelism for Scalable Million-Token Inference</a> (Yang et al., MLSys 2025): pass-KV versus pass-Q for inference, near-linear prefill scaling to 128 H100s; the best systems paper on this week's topic.</li>
<li><span class="tag">Classic paper</span><a href="https://arxiv.org/abs/2205.14135">FlashAttention: Fast and Memory-Efficient Exact Attention with IO-Awareness</a> (Dao et al., NeurIPS 2022): tiling and online softmax, the basis of every long-context kernel and of ring attention's accumulation.</li>
</ul>

Ring attention is one of two ways to split a sequence. The next lesson covers the other, an all-to-all over heads, and what context parallelism looks like inside a serving system rather than a training job.
