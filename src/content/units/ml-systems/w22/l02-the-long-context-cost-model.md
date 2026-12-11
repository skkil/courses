---
course: "ml-systems"
week: 22
kind: "lesson"
order: 2
title: "The cost model: prefill FLOPs, KV bytes, decode reads"
minutes: 9
summary: "How do prefill time, KV memory and decode step time grow with context length, and at what length does attention overtake the linear layers?"
covers:
  - "Deriving prefill FLOPs with a linear and a quadratic term"
  - "The crossover length n* = P/(L·h·d_h) where attention dominates"
  - "Filling in a Cloud-tier table from 8K to 1M tokens"
  - "Checking the model against a published 1M-token prefill"
chapters:
  - { t: "0:00", title: "The question: when does attention take over?" }
  - { t: "1:00", title: "Counting prefill FLOPs: linear part and attention part" }
  - { t: "3:00", title: "The crossover at about 54K tokens" }
  - { t: "4:10", title: "Decode: bytes per step" }
  - { t: "5:10", title: "The Cloud-tier table, column by column" }
  - { t: "7:30", title: "Sanity check: a 1M-token prefill on 128 GPUs" }
  - { t: "8:30", title: "Recap" }
recap:
  - "Prefill FLOPs are about 2·P·n for the weight matrices plus 2·L·(h·d_h)·n² for causal attention."
  - "The two terms are equal at n* = P/(L·h·d_h), about 54K tokens for Qwen3-8B; above that, prefill cost grows quadratically."
  - "Bytes read per decode step are the weight bytes (shared by the batch) plus n times the KV bytes per token (per request)."
  - "On one H100, Qwen3-8B needs about 14.5 s of prefill and 19.3 GB of KV at 128K tokens, and its decode step is about 2.2 times the short-context step."
  - "The same formula predicts a published 1M-token prefill of Llama-3 405B on 128 H100s within about 20%, and shows that more than 80% of that prefill is attention."
---

[Lesson 22.1](../l01-why-long-context-is-different/) named three costs that grow with context length. Now we turn them into formulas you can evaluate for any model, and we answer a precise question: at what context length does attention stop being a small extra and start dominating the cost of a prompt?

## Counting prefill FLOPs

We keep Qwen3-8B as the example: L = 36 layers, h = 32 query heads, h<sub>kv</sub> = 8 KV heads, head dimension d<sub>h</sub> = 128, and P ≈ 8×10<sup>9</sup> parameters. The query width is h·d<sub>h</sub> = 4,096.

Prefill compute has two parts. Here is where each one comes from.

1. **The linear part.** Every weight matrix multiplies every token once. A multiply-add is 2 FLOPs, so the weight matrices cost about 2 FLOPs per parameter per token, or 2·P·n in total.
2. **The attention part.** Per layer and head, the score matrix QK<sup>T</sup> is n × n, and each entry is a dot product of length d<sub>h</sub>: that is 2·n²·d<sub>h</sub> FLOPs. Multiplying the scores by V costs the same again. Over h heads, each of the two products costs 2·n²·(h·d<sub>h</sub>).
3. **The causal mask** means a token attends only to earlier tokens, so a good kernel skips about half of the score matrix. The two products together then cost 2·n²·(h·d<sub>h</sub>) per layer.

Adding both parts over L layers:

<div class="formula">F<sub>prefill</sub>(n) ≈ 2·P·n + 2·L·(h·d<sub>h</sub>)·n<sup>2</sup> = 1.6×10<sup>10</sup>·n + 2.95×10<sup>5</sup>·n<sup>2</sup></div>

The first coefficient is 2 × 8×10<sup>9</sup>. The second is 2 × 36 × 4,096 = 294,912.

## The crossover length

Setting the two terms equal gives the length at which attention costs as much as all the weight matrices together:

<div class="formula">2·P·n&#42; = 2·L·(h·d<sub>h</sub>)·n&#42;<sup>2</sup> &nbsp;⇒&nbsp; n&#42; = P / (L·h·d<sub>h</sub>) = 8×10<sup>9</sup> / (36 × 4,096) ≈ 54K tokens</div>

Below about 54K tokens, a long prompt is "just more tokens": cost grows almost linearly. Above it, attention dominates and cost grows quadratically. At 128K tokens, attention is already about 71% of the prefill FLOPs.

One refinement: the embedding table does no multiplications during prefill (it is a lookup), so strictly P should be the non-embedding parameter count. For Qwen3-8B that moves n&#42; down to roughly 47K. We keep the round 8×10<sup>9</sup> in this week's examples; the shape of the result does not change.

<div class="keyidea">Prefill cost is linear in context length up to n&#42; = P/(L·h·d<sub>h</sub>) and quadratic beyond it. For an 8B model that crossover is around 50K tokens, so 128K-token prompts live firmly in the quadratic regime.</div>

## Decode: count bytes, not FLOPs

A decode step processes one new token per request. It does about 2·P FLOPs of matrix work plus attention over the n cached tokens. That is cheap in FLOPs, but decode is memory-bound ([Week 3](../../w03/)): the time is set by the bytes the GPU must read.

<div class="formula">Bytes per decode step ≈ W + n × 147,456 B &nbsp;&nbsp; (W = weight bytes, shared across the batch; the KV term is per request)</div>

The weight bytes W are read once per step no matter how many requests are batched. The KV term is paid again for every request in the batch. KV reads equal weight reads when n × 147,456 B = 16 GB, at about 108K tokens.

## Worked example: the Cloud tier

Inputs: an H100 SXM with 3.35 TB/s of memory bandwidth and about 990 dense BF16 TFLOPS (half the 1,979 TFLOPS with sparsity that NVIDIA quotes). Weights in BF16 (W = 16 GB). We assume prefill runs at 50% of dense peak, about 495 TFLOPS, which is an estimate for a good FlashAttention kernel. Decode is batch 1 and limited by bandwidth.

<table class="tbl">
<thead><tr><th class="n">Context n</th><th class="n">KV per request</th><th class="n">Prefill FLOPs</th><th class="n">Prefill time (50% of peak)</th><th class="n">Decode step, batch 1</th></tr></thead>
<tbody>
<tr><td class="n">8K</td><td class="n">1.2 GB</td><td class="n">1.5×10<sup>14</sup></td><td class="n">0.3 s</td><td class="n">5.1 ms</td></tr>
<tr><td class="n">32K</td><td class="n">4.8 GB</td><td class="n">8.4×10<sup>14</sup></td><td class="n">1.7 s</td><td class="n">6.2 ms</td></tr>
<tr><td class="n">128K</td><td class="n">19.3 GB</td><td class="n">7.2×10<sup>15</sup></td><td class="n">14.5 s</td><td class="n">10.5 ms</td></tr>
<tr><td class="n">1M (2<sup>20</sup>)</td><td class="n">155 GB</td><td class="n">3.4×10<sup>17</sup></td><td class="n">≈ 690 s</td><td class="n">does not fit</td></tr>
</tbody></table>

To check one row by hand, take n = 131,072 (128K):

- KV: 131,072 × 147,456 B = 19.3 GB.
- Prefill: 1.6×10<sup>10</sup> × 131,072 = 2.1×10<sup>15</sup> linear, plus 2.95×10<sup>5</sup> × 131,072² = 5.1×10<sup>15</sup> attention, total 7.2×10<sup>15</sup> FLOPs. At 4.95×10<sup>14</sup> FLOP/s that is 14.5 s.
- Decode: (16 + 19.3) GB / 3.35 TB/s = 10.5 ms.

Now read the table column by column.

- **Prefill time.** TTFT at 128K is about 15 seconds on one GPU. One such request holds a GPU longer than hundreds of chat requests do.
- **KV per request.** At 128K the KV cache exceeds the weights. With 80 GB, the GPU holds the weights plus at most three such contexts.
- **Decode step.** At 128K a step costs about 2.2 times the short-context step (about 4.8 ms for weights alone), because KV reads now exceed weight reads. Batching does not help this part.

## Sanity check against a published result

Meta's context-parallelism paper (Yang et al., MLSys 2025) reports a 1M-token prefill of Llama-3 405B in 77 seconds on 128 H100s at 63% FLOPS utilisation. Does our formula agree?

Inputs: P = 405×10<sup>9</sup>, L = 126 layers, query width h·d<sub>h</sub> = 16,384, n = 10<sup>6</sup>.

1. Linear: 2 × 405×10<sup>9</sup> × 10<sup>6</sup> = 8.1×10<sup>17</sup> FLOPs.
2. Attention: 2 × 126 × 16,384 × (10<sup>6</sup>)² = 4.1×10<sup>18</sup> FLOPs.
3. Delivered rate: 128 × 990 TFLOPS × 0.63 = 8.0×10<sup>16</sup> FLOP/s.
4. Time: 4.9×10<sup>18</sup> / 8.0×10<sup>16</sup> ≈ 62 s.

The formula gives 62 s against the reported 77 s: the right range for a two-term model. It also shows that at 1M tokens about 84% of a 405B model's prefill is attention, even though the model is fifty times larger than our 8B example.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://kipp.ly/transformer-inference-arithmetic/">Transformer Inference Arithmetic</a> (kipply, 2022): the counting of FLOPs and bytes per token that Lessons 22.2 and 22.3 extend to long contexts.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2411.01783">Context Parallelism for Scalable Million-Token Inference</a> (Yang et al., MLSys 2025): pass-KV versus pass-Q for inference, near-linear prefill scaling to 128 H100s; the best systems paper on this week's topic.</li>
</ul>

The next lesson runs the same model on the Entry tier, where the answer changes character, and looks at what bounds prefill and decode at long context.
