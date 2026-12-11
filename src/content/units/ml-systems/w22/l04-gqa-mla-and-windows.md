---
course: "ml-systems"
week: 22
kind: "lesson"
order: 4
title: "Smaller caches by design: GQA, MLA and windows"
minutes: 8
summary: "How much KV memory do grouped-query attention, latent attention and sliding-window layers save, and what does each one cost?"
covers:
  - "KV savings of MHA, GQA and MQA for a concrete model"
  - "How multi-head latent attention caches one small vector per token"
  - "Computing the KV ratio of a local/global hybrid such as Gemma 3"
chapters:
  - { t: "0:00", title: "The vendor decides your memory plan" }
  - { t: "0:50", title: "Sharing KV heads: MHA, GQA, MQA" }
  - { t: "2:40", title: "Latent attention: cache a compressed vector" }
  - { t: "4:30", title: "Sliding windows and the 5:1 hybrid" }
  - { t: "6:20", title: "Worked example: Qwen3-8B with a Gemma-style pattern at 128K" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Grouped-query attention shares each KV head among several query heads; Qwen3-8B's 32 query heads and 8 KV heads cut KV by 4x relative to multi-head attention."
  - "Multi-head latent attention caches one low-rank latent vector per token and layer, plus a small RoPE key, and rebuilds per-head keys and values from it."
  - "A sliding-window layer keeps only the last w tokens, so its KV is bounded and its attention cost is linear in n."
  - "A 5:1 local/global pattern with a 1,024-token window needs about 0.173 of the all-global KV at 128K tokens, about 5.8x less."
---

Lessons [22.2](../l02-the-long-context-cost-model/) and [22.3](../l03-entry-tier-and-flash-decoding/) showed that KV memory per request is what collapses concurrency at long context. The cheapest place to fix that is the model itself. This lesson covers three architectural levers that shrink the cache by design: sharing KV heads, caching a compressed latent, and limiting how far back some layers look.

## Sharing KV heads: MHA, GQA and MQA

In classic multi-head attention (MHA), every query head has its own key and value head. Grouped-query attention (GQA) lets a group of query heads share one KV head. Multi-query attention (MQA) is the extreme: all query heads share a single KV head.

For a model shaped like Qwen3-8B (36 layers, 32 query heads, head dimension 128, BF16), the KV bytes per token are:

| Variant | KV heads | KV per token | KV at 128K tokens |
|---|---|---|---|
| MHA | 32 | 576 KiB | 77.3 GB |
| GQA (Qwen3-8B as shipped) | 8 | 144 KiB | 19.3 GB |
| MQA | 1 | 18 KiB | 2.4 GB |

GQA cuts KV by 4x here at little quality cost, and it is already baked into every number this week. MQA goes further but loses more quality. It also interacts with tensor parallelism ([Week 25](../../w25/)), which splits heads across devices: with 8 KV heads, up to 8 devices can each own a different KV head, while a single MQA head must be replicated on every device.

## Latent attention: cache a compressed vector

DeepSeek-V2 introduced multi-head latent attention (MLA). Instead of caching per-head keys and values, it caches one low-rank latent vector per token and layer, plus a small decoupled key that carries the rotary position embedding (RoPE). At attention time the engine reconstructs per-head keys and values from the latent.

At inference the up-projections from the latent to keys and values can be absorbed into the query and output projections. Attention then runs directly against the shared latent.

In DeepSeek-V2's configuration the cache holds a 512-element latent plus a 64-element RoPE key, 576 elements per token and layer. Full MHA with that model's 128 heads of dimension 128 would hold 32,768. The paper reports a KV cache 93.3% smaller than its earlier 67B dense model.

MLA changes two things for the serving engineer:

1. **Kernels.** Attention over one shared latent behaves like multi-query attention with a large head dimension, so it needs its own kernels.
2. **Parallelism.** The latent cannot be split by heads, because there is only one. This is why engines added decode-time context parallelism for MLA models, which we meet in [Lesson 22.10](../l10-ulysses-and-serving-cp/).

## Sliding windows and local/global hybrids

A sliding-window layer attends only to the last w tokens. Its KV is bounded at w entries, and its attention cost is linear in n rather than quadratic. Mistral 7B used a window in every layer: information from further back reaches the current token only indirectly, passed upward through the stacked layers.

Most recent models interleave instead. A few **global** layers attend to the whole context, and the rest are **local** (windowed). Gemma 3 uses five local layers with a 1,024-token window for each global layer. The global layers keep full retrieval ability; the local layers handle nearby structure cheaply.

<div class="keyidea">Architectural levers save KV by changing what the model stores: fewer KV heads, a compressed latent, or a bounded window in most layers. They cost nothing at serving time in accuracy, because the model was trained that way, but they reshape the engine's caches.</div>

## Worked example: a 5:1 pattern at 128K tokens

Question: how much KV does a 5:1 local/global pattern with a 1,024-token window save at 128K tokens (131,072)?

1. One layer in six is global and keeps all n entries: a fraction 1/6 of the all-global KV.
2. Five layers in six are local and keep 1,024 of the n entries: a fraction (5/6) × 1,024/131,072.
3. Adding them:

<div class="formula">KV ratio ≈ 1/6 + (5/6) × 1024/131072 ≈ 0.1667 + 0.0065 ≈ 0.173, about 5.8x smaller than all-global</div>

Applied to Qwen3-8B's dimensions, the 19.3 GB of KV at 128K would become about 3.3 GB. Notice that the global layers now dominate: at long context the saving approaches 6x (the ratio of all layers to global layers) and no more. For comparison, a window in every layer (Mistral-style, w = 4,096) keeps 4,096/131,072 = 3.1% of the KV at 128K, but gives up direct long-range retrieval.

These savings are free in accuracy because the model was trained with them. They are not free for the engine, which now has to manage caches of different shapes. That is the subject of the next lesson.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2405.04434">DeepSeek-V2: A Strong, Economical, and Efficient Mixture-of-Experts Language Model</a> (DeepSeek-AI, 2024): multi-head latent attention; read the MLA section and its KV comparison.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2503.19786">Gemma 3 Technical Report</a> (Gemma Team, 2025): the local/global interleaving and its KV-memory motivation.</li>
</ul>

Next: what sliding windows and recurrent layers do to an engine's memory manager and its prefix cache.
