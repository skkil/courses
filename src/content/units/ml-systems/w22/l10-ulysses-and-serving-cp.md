---
course: "ml-systems"
week: 22
kind: "lesson"
order: 10
title: "Ulysses and context parallelism at serving time"
minutes: 7
summary: "How does all-to-all sequence parallelism differ from ring attention, and how do serving systems split long prefills and long decodes across GPUs?"
covers:
  - "How DeepSpeed Ulysses swaps a sequence split for a head split around attention"
  - "Choosing Ulysses inside a node and ring attention across nodes"
  - "Serving-time context parallelism for prefill and decode, and the gang-scheduling cost"
chapters:
  - { t: "0:00", title: "A second way to split a sequence" }
  - { t: "0:50", title: "Ulysses: all-to-all on heads" }
  - { t: "3:00", title: "Worked example: 128K tokens on one 8-GPU node" }
  - { t: "4:20", title: "Context parallelism in serving: prefill and decode" }
  - { t: "6:20", title: "Recap" }
recap:
  - "DeepSpeed Ulysses shards the sequence for the linear layers and uses an all-to-all before attention so that each device holds the full sequence for a subset of heads."
  - "Ulysses's per-device traffic stays constant when the device count grows with the sequence, but its parallelism is capped by the number of heads, by KV heads under GQA."
  - "Production systems combine both: Ulysses inside a node over fast links, ring attention across nodes."
  - "At serving time, long prefills are spread over GPU groups (Mooncake, LoongServe), and long decodes shard the KV and merge partial attention results, which matters most for latent-attention models."
  - "Each such request becomes a gang-scheduled multi-GPU job, which is a scheduling problem for the fleet."
---

[Lesson 22.9](../l09-ring-attention/) split a long sequence by passing KV blocks around a ring. There is a second way, which rearranges the data once so that attention itself needs no communication. This lesson covers it, then looks at how serving systems, whose shapes differ from training, actually use context parallelism.

## Ulysses: all-to-all on heads

DeepSpeed Ulysses (Jacobs et al., 2023) keeps the sequence split where it is cheap and switches to a head split where attention needs the whole sequence.

1. **Linear layers**: each of P devices holds n/P tokens with all heads. Matrix multiplications are per token, so this needs no communication.
2. **All-to-all before attention**: devices exchange slices so that each one ends up holding all n tokens for h/P of the heads (queries, keys and values).
3. **Attention**: each device computes ordinary attention for its heads over the full sequence. Heads are independent, so nothing else moves.
4. **All-to-all after attention**: transpose back to the sequence split for the next linear layers.

Two properties follow. First, the data each device sends in an all-to-all is proportional to its local n/P tokens, so if P grows together with n, per-device traffic stays constant. Second, parallelism is capped by the number of heads. Under GQA the cap is the number of KV heads, unless KV heads are replicated.

<div class="keyidea">Ring attention moves KV during attention and scales with sequence length; Ulysses moves activations around attention and scales with head count. Use all-to-all where links are fast and heads are plentiful, and the ring where they are not.</div>

## Worked example: 128K tokens on one 8-GPU node

Inputs: Qwen3-8B (32 query heads, 8 KV heads, head dimension 128, BF16), a 128K-token prompt (131,072), 8 GPUs connected by NVLink at about 450 GB/s, 500 TFLOPS effective per GPU (an estimate).

1. **Cap**: 8 KV heads allow 8-way Ulysses with one KV head (and four query heads) per GPU.
2. **Traffic in**: each GPU holds 16,384 tokens. Per token it carries queries plus keys and values, (32 + 2 × 8) × 128 × 2 = 12,288 B. It keeps 1/8 and sends 7/8: 16,384 × 12,288 × 7/8 ≈ 176 MB per layer.
3. **Traffic out**: the attention outputs, 16,384 × 32 × 128 × 2 × 7/8 ≈ 117 MB per layer.
4. **Time**: about 294 MB / 450 GB/s ≈ 0.65 ms per layer.
5. **Compute**: causal attention for 4 heads over 131,072 tokens is 2 × 131,072² × 4 × 128 ≈ 1.8×10<sup>13</sup> FLOPs, about 35 ms per layer at 500 TFLOPS.

Communication is under 2% of attention compute, so Ulysses is an easy win inside a node. Across nodes, at 50 GB/s, the same traffic takes about 5.9 ms per layer and splitting across more than 8 GPUs would exceed the head cap. That is why production systems combine both methods: Ulysses within a node, ring across nodes.

## Context parallelism at serving time

Training uses context parallelism for every layer and every step, with fixed shapes. Serving has different shapes, and the two phases need different treatment.

**Prefill of one very long request** can be spread across a group of GPUs, using the methods above. Two serving systems show the design space:

- Mooncake uses chunked pipeline parallelism across nodes for long prefills: the prompt is cut into chunks that flow through a pipeline of nodes.
- LoongServe scales the degree of sequence parallelism elastically, per request and per phase, so a long request gets many GPUs during prefill and fewer during decode.

**Decode of a long request** has one query token per step, so there is little compute to split; the work is reading KV. Engines shard a long request's KV across devices, let each compute partial attention over its shard, and combine the partial results with the same max-and-sum merge as flash decoding ([Lesson 22.3](../l03-entry-tier-and-flash-decoding/)). Each device adds its own memory bandwidth to the step. This decode-time context parallelism matters most for latent-attention models, whose single latent cannot be sharded by heads ([Lesson 22.4](../l04-gqa-mla-and-windows/)).

Each of these turns one long request into a gang-scheduled multi-GPU job: several GPUs must be free at the same time, for the same request. That is a scheduling problem for the fleet ([Week 28](../../w28/)), and an open one when long and short requests share the hardware.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2309.14509">DeepSpeed Ulysses: System Optimizations for Enabling Training of Extreme Long Sequence Transformer Models</a> (Jacobs et al., 2023): all-to-all sequence parallelism over heads.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2404.09526">LoongServe: Efficiently Serving Long-Context Large Language Models with Elastic Sequence Parallelism</a> (Wu et al., SOSP 2024): changing the degree of sequence parallelism per request and phase.</li>
<li><span class="tag">Paper</span><a href="https://usenix.org/conference/fast25/presentation/qin">Mooncake: Trading More Storage for Less Computation</a> (Qin et al., FAST 2025): a KV-centric serving architecture with long-context prefill handling and a disaggregated KV store.</li>
</ul>

We now have four families of answers. The next lesson asks the uncomfortable question: after any of them, how do you know the model still works?
