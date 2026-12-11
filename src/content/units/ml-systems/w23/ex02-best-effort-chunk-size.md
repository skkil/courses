---
course: "ml-systems"
week: 23
kind: "exercise"
order: 2
title: "How long may a best-effort prefill chunk be?"
minutes: 9
summary: "Given a deadline job with a 10 ms deadline, find the longest non-preemptible best-effort section, convert it into prefill tokens for an 8B model on the Entry tier, and decide what a 2,048-token chunked prefill must change."
covers:
  - "Computing Q_max = D − s·C − J for a concrete job"
  - "Converting a time budget into prefill tokens per preemption point"
  - "Choosing between finer yielding and a looser deadline"
chapters:
  - { t: "0:00", title: "The question" }
  - { t: "1:00", title: "The longest non-preemptible section" }
  - { t: "2:40", title: "From milliseconds to prefill tokens" }
  - { t: "5:00", title: "What a 2,048-token chunk would need" }
  - { t: "7:30", title: "Sanity check and the general rule" }
---

## The problem

A latency-critical (LC) inference shares an Entry-tier GPU with best-effort (BE) LLM prefill. Use the limited-preemption bound of [Lesson 23.8](../l08-real-time-scheduling-theory/):

<div class="formula">Q<sub>max</sub> = D − s·C − J &nbsp;&nbsp; (minus a safety margin)</div>

| Quantity | Value |
|---|---|
| LC exclusive time C | 5 ms |
| Co-run slowdown s | 1.3 |
| Jitter J | 0.5 ms |
| LC deadline D | 10 ms |
| BE model | 8B parameters at 4.9 bits per weight, 36 layers of equal cost |
| Prefill cost | about 16 GFLOP per token (2 FLOPs per parameter) |
| Entry-tier effective compute | 40 TFLOPS |

Produce:

- (a) the longest non-preemptible BE section allowed (use a 0.5 ms margin);
- (b) how many prefill tokens fit in that section if the BE engine can only yield between whole forward passes, and how many if it can yield between layers;
- (c) what must change if the BE engine uses chunked prefill at 2,048 tokens, including whether a 30 ms LC deadline would be enough.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Plug the table into the formula first. The weight precision (4.9 bits) changes memory traffic, not the FLOPs of prefill, so you can ignore it for (b).</p></details>

<details class="qz"><summary>Hint 2</summary><p>Prefill time per token for the whole model is FLOPs per token divided by FLOP/s. Per layer, divide again by the number of layers.</p></details>

<details class="qz"><summary>Hint 3</summary><p>For (c), compute how long one layer takes on a 2,048-token chunk and compare it with Q<sub>max</sub>. Then recompute Q<sub>max</sub> with D = 30 ms.</p></details>

## Worked solution

1. **Longest non-preemptible section.** Q<sub>max</sub> = D − s·C − J = 10 − 1.3 × 5 − 0.5 = 10 − 6.5 − 0.5 = 3 ms. With a 0.5 ms margin, **Q<sub>max</sub> ≈ 2.5 ms**.

2. **Prefill time per token.** Prefill is compute-bound, so time per token for the whole model is 16 × 10<sup>9</sup> FLOP / 40 × 10<sup>12</sup> FLOP/s = 0.4 ms per token.

3. **Tokens per section, yielding between forward passes.** 2.5 ms / 0.4 ms per token ≈ 6 tokens. **About 6 tokens per chunk**, which is useless: prefill at that chunk size wastes most of the GPU's efficiency, which needs hundreds of tokens per GEMM.

4. **Tokens per section, yielding between layers.** One layer costs 0.4 / 36 ≈ 0.0111 ms per token. So 2.5 ms allows 2.5 / 0.0111 ≈ **225 tokens per layer-level preemption point**. Preemption points must therefore sit inside the model, not between forward passes.

5. **A 2,048-token chunk.** The whole forward pass costs 2,048 × 0.4 ≈ 819 ms, and one layer costs 819 / 36 ≈ 22.8 ms, nine times Q<sub>max</sub>. The engine has two options:
   - yield at sub-layer granularity, splitting each layer's GEMMs into pieces of at most about 2.5 ms (as Valve and Hummingbird do); or
   - use chunks of about 200 tokens with layer-boundary yielding, accepting lower prefill efficiency.

6. **A looser deadline.** With D = 30 ms, Q<sub>max</sub> = 30 − 6.5 − 0.5 = 23 ms. One layer of a 2,048-token chunk (22.8 ms) then fits, but with only about 0.2 ms to spare, so in practice you would still keep a margin by trimming the chunk slightly. **Answer for (c): either sub-layer yielding or about 200-token chunks at D = 10 ms; at D = 30 ms, layer-boundary yielding at 2,048 tokens is just enough.**

Sanity check. A 3x looser deadline (10 to 30 ms) raised Q<sub>max</sub> almost 8x (3 to 23 ms), because s·C + J is a fixed cost subtracted from D. That is the general shape: near the limit, a little extra slack buys a lot of chunk length. As a second check, 225 tokens per layer at 0.0111 ms per token-layer is 2.5 ms, which matches the budget.

## Takeaway

The deadline's slack, not the deadline itself, sets how finely best-effort work must be chopped. Tight slack pushes preemption points inside the model (layer or sub-layer), while loose slack lets ordinary chunked prefill run untouched.
