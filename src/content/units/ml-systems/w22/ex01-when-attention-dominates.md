---
course: "ml-systems"
week: 22
kind: "exercise"
order: 1
title: "At what context length does attention dominate prefill?"
minutes: 8
summary: "Derive the context length at which causal attention FLOPs equal linear-layer FLOPs in prefill, and compare an 8B and a 70B model at 128K tokens."
covers:
  - "Deriving n* = P/(L·h·d_h) from the two prefill terms"
  - "Comparing how quickly small and large models enter the quadratic regime"
chapters:
  - { t: "0:00", title: "The question" }
  - { t: "1:00", title: "The two prefill terms" }
  - { t: "3:00", title: "Solving for n* and evaluating two models" }
  - { t: "5:30", title: "What it means at 128K, and a sanity check" }
---

## The problem

This exercise practises the cost model of [Lesson 22.2](../l02-the-long-context-cost-model/).

A model has P parameters, L layers and query width h·d<sub>h</sub> (query heads times head dimension). Derive the context length n&#42; at which causal attention FLOPs in prefill equal the linear-layer FLOPs. Evaluate n&#42; for two models, then explain what the difference means for serving each of them at 128K tokens.

| Model | P | L | Query width h·d<sub>h</sub> |
|---|---|---|---|
| Qwen3-8B | 8×10<sup>9</sup> | 36 | 4,096 |
| A 70B model | 7×10<sup>10</sup> | 80 | 8,192 |

Produce: the formula for n&#42;, its value for both models, the fraction of prefill FLOPs spent in attention at 128K for both, and two consequences for serving.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Write down the FLOPs of the weight matrices per token, then the FLOPs of QK<sup>T</sup> and of multiplying the scores by V for a whole layer.</p></details>

<details class="qz"><summary>Hint 2</summary><p>Linear FLOPs are 2Pn. Each of the two attention products costs 2n<sup>2</sup>·h·d<sub>h</sub> per layer, and the causal mask halves their sum.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Set 2Pn = 2L(h·d<sub>h</sub>)n<sup>2</sup> and divide both sides by 2n.</p></details>

## Worked solution

1. **Linear FLOPs.** Each parameter takes part in one multiply-add per token, 2 FLOPs, so the weight matrices cost 2·P·n.
2. **Attention FLOPs.** Per layer, QK<sup>T</sup> costs 2·n<sup>2</sup>·h·d<sub>h</sub> and AV costs the same. The causal mask halves the useful work, so attention costs 2·n<sup>2</sup>·(h·d<sub>h</sub>) per layer and 2·L·(h·d<sub>h</sub>)·n<sup>2</sup> in total.
3. **Equate and solve.** 2·P·n&#42; = 2·L·(h·d<sub>h</sub>)·n&#42;<sup>2</sup> gives **n&#42; = P / (L·h·d<sub>h</sub>)**.
4. **Qwen3-8B.** n&#42; = 8×10<sup>9</sup> / (36 × 4,096) = 8×10<sup>9</sup> / 147,456 ≈ **54K tokens** (54,253).
5. **70B model.** n&#42; = 7×10<sup>10</sup> / (80 × 8,192) = 7×10<sup>10</sup> / 655,360 ≈ **107K tokens** (106,812).
6. **Attention share at 128K (n = 131,072).** For Qwen3-8B: attention 2.95×10<sup>5</sup> × 131,072<sup>2</sup> = 5.1×10<sup>15</sup> of a total 7.2×10<sup>15</sup> FLOPs, about **71%**. For the 70B model: linear 2 × 7×10<sup>10</sup> × 131,072 = 1.8×10<sup>16</sup>, attention 2 × 80 × 8,192 × 131,072<sup>2</sup> = 2.3×10<sup>16</sup>, so attention is about **55%**: roughly balanced.
7. **Why the difference.** Larger models have more parameters per unit of attention width (P grows roughly with width squared times depth, attention FLOPs with width times depth), so attention takes over at longer contexts.
8. **Consequences for serving.** First, attention-specific optimisations (sparse prefill, context parallelism, better attention kernels) pay off more for small models at long context. Second, the TTFT of small models grows faster than linearly well before that of large ones, so a small model's long-context latency advantage shrinks as prompts grow.

Sanity check: a second way to see step 6 is that the attention share at length n is n/(n + n&#42;). For Qwen3-8B at 131,072 that is 131,072 / (131,072 + 54,253) ≈ 0.71, and for the 70B model 131,072 / (131,072 + 106,812) ≈ 0.55, matching the direct computation. In the limit n ≪ n&#42; the share goes to zero (short prompts are "just more tokens"), and for n ≫ n&#42; it goes to one.

## Takeaway

The crossover n&#42; = P/(L·h·d<sub>h</sub>) tells you, from three numbers in a model's config, where prefill turns quadratic. Small models reach it first, so long-context engineering pays off soonest there.
