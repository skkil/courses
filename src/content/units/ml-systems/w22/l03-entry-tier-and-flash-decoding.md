---
course: "ml-systems"
week: 22
kind: "lesson"
order: 3
title: "Where the time goes: Entry tier and flash decoding"
minutes: 8
summary: "What limits long context on a small GPU, what bounds prefill and decode at long context, and why decode needs a split-K attention kernel?"
covers:
  - "Sizing context on an 8 GB card with 16-bit and 8-bit KV"
  - "What bounds prefill and what bounds decode at long context, with the remedies for each"
  - "How flash decoding splits one sequence across all SMs and merges the parts exactly"
chapters:
  - { t: "0:00", title: "The same model on an 8 GB card" }
  - { t: "2:00", title: "Prefill versus decode: two different bottlenecks" }
  - { t: "4:00", title: "Why one long decode leaves the GPU idle" }
  - { t: "5:20", title: "Flash decoding: split the KV, merge with rescaling" }
  - { t: "7:10", title: "Recap" }
recap:
  - "On the Entry tier, Qwen3-8B at 4.9 bits per weight leaves about 2.5 GB for KV: about 17K tokens in BF16 and about 32K with llama.cpp's 8-bit q8_0 cache."
  - "On small GPUs long context is a memory problem first; the practical answers are KV quantisation, smaller models and offloading."
  - "At long context prefill is compute-bound and grows quadratically, while decode is memory-bound and dominated by per-request KV reads."
  - "Flash decoding splits one sequence's KV into chunks processed in parallel and merges the partial results with the same max-and-sum rescaling as FlashAttention, so the result is exact."
---

[Lesson 22.2](../l02-the-long-context-cost-model/) put numbers on long context for an 80 GB Cloud GPU, where compute time was the headline. On a small GPU the first wall you hit is different. This lesson runs the same model on the Entry tier, then separates what bounds prefill from what bounds decode, and ends with the kernel trick every long-context engine uses for decode.

## The same model on an 8 GB card

Inputs: the Entry tier, an 8 GB consumer GPU (RTX 4060 class: 272 GB/s and about 45 TFLOPS effective FP16, as an estimate). The model is Qwen3-8B quantised to 4.9 bits per weight, which is about 4.9 GB. After the runtime and workspace, about 2.5 GB remain for the KV cache.

How many tokens of context fit in 2.5 GB depends on the KV precision. KV bytes per token are 147,456 B in 16 bits ([Lesson 22.1](../l01-why-long-context-is-different/)); other formats scale this by their bits per element.

| KV cache type | Bits per element | Bytes per token | Context in 2.5 GB |
|---|---|---|---|
| BF16 or F16 | 16 | 147,456 | about 17K tokens |
| llama.cpp <code>q8_0</code> | 8.5 | 78,336 | about 32K tokens |
| llama.cpp <code>q4_0</code> | 4.5 | 41,472 | about 60K tokens |

(The q8_0 format stores 32 one-byte values plus one 2-byte scale, hence 8.5 bits per element; q4_0 stores 32 half-byte values plus a scale, hence 4.5.) This budget is shared by all requests, so "32K tokens" means one 32K request or eight 4K requests, not 32K each.

Compute is the second wall. Prefilling 32K tokens takes 8.4×10<sup>14</sup> FLOPs (from the formula in Lesson 22.2). At an assumed 50% of 45 TFLOPS, that is roughly 37 seconds before the first token appears.

So on this tier long context is a memory problem first and a compute problem second. The practical answers are KV quantisation ([Lesson 22.8](../l08-quantisation-and-sparse-reads/)), smaller models and offloading ([Week 14](../../w14/)). The lab uses a 1.5B model, Qwen2.5-1.5B (28 layers, 2 KV heads, head dimension 128). Its 16-bit KV is 2 × 28 × 2 × 128 × 2 = 28,672 B = 28 KiB per token, under 1 GB at 32K tokens, so every tier can run it.

## Prefill and decode have different bottlenecks

The cost model says that prefill and decode at long context are limited by different resources, so they need different remedies.

<div class="grid2"><div class="pan"><h4>Prefill</h4><p style="margin:0">Compute-bound. Linear in n below about 50K tokens for 8B-class models, quadratic above. Kernel quality matters (FlashAttention 2 and 3, cuDNN attention, FlashInfer). Remedies: sparse prefill attention (MInference), fewer full-attention layers (hybrids), splitting across devices (context parallelism), and avoiding the prefill entirely with prefix caching (Week 20).</p></div><div class="pan"><h4>Decode</h4><p style="margin:0">Memory-bound, and at long context dominated by per-request KV reads that batching cannot amortise. Kernel answer: split-K "flash decoding" so one long sequence uses all SMs. Remedies: smaller KV (GQA, latent attention, quantisation), fewer KV entries (eviction, windows), fewer entries read per step (query-aware sparsity), or more bandwidth (spread KV across devices).</p></div></div>

Every remedy in these two panels gets its own lesson this week. Notice that prefix caching ([Week 20](../../w20/)) appears on the prefill side: a cache hit removes the prefill entirely, which no kernel can match. We come back to it in [Lesson 22.12](../l12-long-and-short-together/).

<div class="keyidea">At long context, prefill is a compute problem that grows quadratically and decode is a bandwidth problem dominated by each request's own KV reads. Choose the remedy by which one hurts.</div>

## Why one long decode leaves the GPU idle

The "kernel answer" in the decode panel needs a mechanism. In decode there is only one query row per head: the new token. The attention for that row is a dot product with every cached key, a softmax, and a weighted sum of every cached value.

A naive kernel assigns one thread block to each (sequence, head) pair and walks the whole KV sequence inside that block.

An H100 has 132 streaming multiprocessors (SMs, the GPU's independent compute units). At batch 1 with 32 query heads, a naive kernel launches 32 blocks, so roughly three quarters of the SMs sit idle.

Each busy block also walks 128K keys one tile at a time. The step is slow because too little of the chip is reading memory.

## Flash decoding: split the KV, merge exactly

Flash decoding (Dao, Haziza, Massa and Sizov, 2023) splits the KV sequence of one request into chunks and gives each chunk its own block. Each block computes, for its chunk i:

- the local maximum score m<sub>i</sub>,
- the local normaliser l<sub>i</sub> = Σ exp(s − m<sub>i</sub>) over the chunk's scores s,
- the local weighted sum of values o<sub>i</sub> (with the same exponentials).

A small reduction then merges the chunks with the rescaling trick that FlashAttention uses across tiles ([Week 17](../../w17/)):

<div class="formula">m = max<sub>i</sub> m<sub>i</sub>; &nbsp; l = Σ<sub>i</sub> e<sup>m<sub>i</sub>−m</sup> l<sub>i</sub>; &nbsp; output = Σ<sub>i</sub> e<sup>m<sub>i</sub>−m</sup> o<sub>i</sub> / l</div>

The result is exactly the softmax-weighted sum over the whole sequence; nothing is approximated. What changes is parallelism: a 128K-token sequence split into chunks of a few thousand tokens yields enough blocks to keep every SM reading KV at full bandwidth. That is why the decode step times in Lesson 22.2 assumed the full 3.35 TB/s.

All major engines implement this split: llama.cpp, vLLM (through FlashInfer and its own kernels) and TensorRT-LLM. The llama.cpp CUDA dispatcher is a good place to read how a real engine picks a kernel variant by head size, batch and KV type.

## Go deeper

<ul class="reads">
<li><span class="tag">Blog</span><a href="https://crfm.stanford.edu/2023/10/12/flashdecoding.html">Flash-Decoding for long-context inference</a> (Dao, Haziza, Massa, Sizov, 2023): split-K attention for decode, with clear diagrams of why one query row leaves the GPU idle.</li>
<li><span class="tag">Code</span><a href="https://raw.githubusercontent.com/ggml-org/llama.cpp/master/ggml/src/ggml-cuda/fattn.cu">llama.cpp CUDA flash-attention dispatch</a> (ggml-org): read how kernel variants are chosen by head size, batch and KV type, including quantised KV.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2307.08691">FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning</a> (Dao, ICLR 2024): work partitioning across sequence length, the step towards efficient long-sequence kernels.</li>
</ul>

With the costs in hand, the next lesson starts on the first family of answers: model architectures that make the cache smaller by design.
