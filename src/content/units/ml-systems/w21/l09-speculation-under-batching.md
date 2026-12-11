---
course: "ml-systems"
week: 21
kind: "lesson"
order: 9
title: "Speculation under batching: where it stops helping"
minutes: 9
summary: "At what concurrency does speculative decoding stop being free, and when does it become a net loss?"
covers:
  - "Model a step on n tokens as the maximum of weight-read time and compute time"
  - "Compute per-request speedup versus concurrency for an 8B BF16 target on the Cloud tier"
  - "Find the point where speculation stops being free and the break-even point"
  - "Estimate the same points on the Entry tier"
chapters:
  - { t: "0:00", title: "The hook: speculation made throughput worse" }
  - { t: "1:00", title: "Batching and speculation compete for the same idle compute" }
  - { t: "2:30", title: "A step-time model" }
  - { t: "3:50", title: "Worked example: 8B BF16 on the Cloud tier" }
  - { t: "6:40", title: "The Entry tier: a much earlier knee" }
  - { t: "8:10", title: "Recap" }
recap:
  - "With B concurrent requests each verifying γ + 1 positions, a step carries B(γ + 1) tokens; below the compute knee the extra tokens are free, above it every token costs time and rejected tokens are pure waste."
  - "A simple step-time model is t(n) = max(W/BW, n·F_tok/P): weight-read time or compute time, whichever is larger."
  - "For an 8B BF16 target on the Cloud tier with an EAGLE-like head (γ = 3, α = 0.7), speculation keeps its 2.2x gain up to about 73 requests and falls to 0.70x at 256 requests; break-even is near 176."
  - "On the Entry tier with a 4.9-bit 8B model the knee is about 50 tokens, so with γ = 3 speculation stops being free near 12 to 13 concurrent requests."
  - "A separate draft model makes the loss arrive earlier, because its own step also stops being negligible at high concurrency."
---

[Lesson 8](../l08-speculation-inside-the-engine/) left one simplification for last: that verification always costs one memory-bound step. A realistic incident: a replica runs at 60 concurrent requests, you enable speculation with γ = 4, and throughput gets worse. This lesson adds concurrency to the speedup model and shows exactly where, and why, speculation stops helping.

## The competition for idle compute

Batching and speculation both convert idle arithmetic into more tokens per weight read. [Week 19](../../w19/)'s continuous batching does it across requests; speculation does it within one.

With B concurrent requests each verifying γ + 1 positions, a step carries

<div class="formula">n = B(γ + 1) tokens</div>

As long as n is below the compute knee, both tricks are free. Once n passes it, every extra token costs real time, and rejected tokens are pure waste: arithmetic that could have carried another request's token.

That explains the incident above. On the Cloud tier with an 8B BF16 model, 60 × 5 = 300 verify tokens per step sits right at the roughly 295-token knee. Verification is no longer free, and the rejected tokens consume compute that batching was already using.

## A step-time model

We need the time of one target step on n tokens. A simple model takes the larger of two lower bounds:

<div class="formula">t(n) = max(W/BW, n·F<sub>tok</sub>/P)</div>

Here W is the weight bytes, BW the memory bandwidth, F<sub>tok</sub> the FLOPs per token (about two per parameter) and P the peak FLOP rate. This model ignores attention and KV reads; Lesson 10 shows when that matters.

With speculation, a round for each request takes t(B(γ + 1)) plus the draft time, and commits E tokens on average. Without it, each step takes t(B) and commits one token per request.

<div class="keyidea">Speculation's gain is free only while B(γ + 1) stays below the compute knee. Past the knee, the verify step grows linearly with concurrency while the committed tokens per round stay fixed, so the gain shrinks and eventually turns into a loss.</div>

## Worked example: an 8B BF16 target on the Cloud tier

**Inputs.**

- Target: 8B parameters in BF16, so W = 16 GB and F<sub>tok</sub> = 16 GFLOP.
- Cloud tier: BW = 3.35 TB/s, P ≈ 990 dense BF16 TFLOPS.
- Draft: an EAGLE-like head costing 0.15 of a memory-bound step per round (about 0.72 ms for its several small steps, an estimate).
- γ = 3 and α = 0.7.

**Step 1: the two time scales.** A memory-bound step is 16 GB / 3.35 TB/s ≈ 4.8 ms. The knee is where n × 16 GFLOP / 990 TFLOPS reaches 4.8 ms: about 295 tokens.

**Step 2: tokens per round.** E = (1 − 0.7<sup>4</sup>)/(1 − 0.7) ≈ 2.53 tokens.

**Step 3: evaluate the model at each concurrency.** Per-request rate with speculation is E / (t(4B) + 0.72 ms); without speculation it is 1 / t(B).

<table class="tbl">
<thead><tr><th class="n">Concurrency B</th><th class="n">verify tokens</th><th class="n">verify step (ms)</th><th class="n">round (ms)</th><th class="n">tok/s per request, spec</th><th class="n">tok/s per request, no spec</th><th class="n">ratio</th></tr></thead>
<tbody>
<tr><td class="n">1</td><td class="n">4</td><td class="n">4.8</td><td class="n">5.5</td><td class="n">461</td><td class="n">209</td><td class="n">2.20</td></tr>
<tr><td class="n">32</td><td class="n">128</td><td class="n">4.8</td><td class="n">5.5</td><td class="n">461</td><td class="n">209</td><td class="n">2.20</td></tr>
<tr><td class="n">64</td><td class="n">256</td><td class="n">4.8</td><td class="n">5.5</td><td class="n">461</td><td class="n">209</td><td class="n">2.20</td></tr>
<tr><td class="n">128</td><td class="n">512</td><td class="n">8.3</td><td class="n">9.0</td><td class="n">282</td><td class="n">209</td><td class="n">1.35</td></tr>
<tr><td class="n">256</td><td class="n">1,024</td><td class="n">16.6</td><td class="n">17.3</td><td class="n">147</td><td class="n">209</td><td class="n">0.70</td></tr>
</tbody></table>

The baseline column stays at 209 tokens/s because even 256 tokens per step is below the knee without speculation.

**Step 4: read the table.** In this idealised model speculation is free while 4B ≤ 295, that is up to about B = 73. Beyond that the ratio falls: 1.35 at 128 and a 30% loss (0.70) at 256. Setting 2.53 / (B × 4 × 0.0162 ms + 0.72 ms) equal to 1/4.8 ms gives break-even near B = 176.

You can reproduce the table and the two crossing points:

```python
T, Ft, P = 16e9 / 3.35e12, 16e9, 990e12        # step (s), FLOP per token, FLOP/s
step = lambda n: max(T, n * Ft / P)
a, g, draft = 0.7, 3, 0.15 * T
E = (1 - a ** (g + 1)) / (1 - a)
for B in (1, 32, 64, 128, 256):
    spec, base = E / (step(B * (g + 1)) + draft), 1 / step(B)
    print(B, round(spec), round(base), round(spec / base, 2))
print("free up to B =", T / (Ft / P) / (g + 1), " break-even B =", (E * T - draft) / ((g + 1) * Ft / P))
```

With a separate draft model the draft's own step also stops being negligible at high B, so the loss arrives earlier than in this table.

## The Entry tier: a much earlier knee

Repeat the reasoning for an 8B model at 4.9 bits per weight on the Entry tier ([Lesson 1](../l01-idle-compute-in-decode/)). The memory-bound step is about 18 ms and the knee is around 50 tokens. With γ = 3 each request verifies 4 tokens, so the verify step leaves the memory-bound regime at 50 / 4, about 12 to 13 concurrent requests. Beyond that, speculation costs real time on every step.

With the same head (0.15 of a step per round) and α = 0.7, this idealised model still puts break-even near 30 requests. Dequantisation overhead and attention move both points earlier. That is why a single consumer GPU serving several users at once often sees little gain from speculation. [Exercise 3](../ex03-where-is-the-knee/) works the Workstation tier.

## Go deeper

<ul class="reads">
<li><span class="tag">Book</span><a href="https://jax-ml.github.io/scaling-book/inference/">How to Scale Your Model: Transformer Inference</a> (Austin et al., Google DeepMind, 2025): the roofline treatment of decode that underlies Lessons 1 and 9.</li>
<li><span class="tag">Start here</span><a href="https://docs.vllm.ai/en/latest/features/speculative_decoding/">vLLM documentation: Speculative Decoding</a> (vLLM project, 2026): current list of methods (draft model, n-gram, suffix, MTP, EAGLE-3 and others), configuration syntax, and the guidance that gains are largest at low to medium QPS.</li>
</ul>

This model left out the KV cache. The next lesson puts it back, and finds that at long context the knee moves far out, then asks who should turn speculation on and off.
