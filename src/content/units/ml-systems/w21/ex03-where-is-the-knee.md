---
course: "ml-systems"
week: 21
kind: "exercise"
order: 3
title: "Find where speculation stops paying on the Workstation tier"
minutes: 10
summary: "For a 14B model at 4.9 bits per weight on a 24 GB Workstation GPU with an EAGLE-style head, what are the step time, the compute knee and the concurrency at which speculation becomes a net loss?"
covers:
  - "Compute the memory-bound step time and the compute knee from bytes and FLOPs"
  - "Find the break-even concurrency with the step-time model"
chapters:
  - { t: "0:00", title: "The question and the given values" }
  - { t: "1:00", title: "Step time and the knee" }
  - { t: "3:30", title: "Speculation while verification is free" }
  - { t: "5:30", title: "Past the knee: solving for break-even" }
  - { t: "8:30", title: "The answer and a sanity check" }
---

## The problem

This exercise practises the step-time model of [Lesson 9](../l09-speculation-under-batching/) with the speedup model of [Lesson 4](../l04-the-speedup-model/).

| Given | Value |
|---|---|
| Target | 14B dense model at 4.9 bits per weight |
| Hardware | Workstation tier: about 1 TB/s; assume 150 TFLOPS effective FP16 for this problem |
| Draft | EAGLE-style head costing 0.08 of a target step per draft step |
| Draft length and acceptance | γ = 4, α = 0.75 |

Estimate, ignoring attention:

(a) the memory-bound step time;
(b) the token count at the compute knee;
(c) the concurrency at which speculation's per-request ratio falls below 1.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Weight bytes are parameters × bits / 8. FLOPs per token are 2 × parameters. The knee is where n tokens of compute take as long as one weight read.</p></details>

<details class="qz"><summary>Hint 2</summary><p>With B requests each verifying γ + 1 = 5 positions, the verify step carries 5B tokens. Draft time per round is γ × 0.08 × the memory-bound step, and it does not depend on B in this model.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Past the knee, the round time is 5B × (time per token) + draft time. Set E / (round time) equal to the baseline's 1 / (step time) and solve for B. Check that the baseline is still memory-bound at that B.</p></details>

## Worked solution

1. *Weight bytes and the memory-bound step (part a).* Weights: 14 × 10<sup>9</sup> × 4.9 / 8 ≈ 8.58 GB. At 1 TB/s the step reads them in **about 8.6 ms**.

2. *Compute per token and the knee (part b).* FLOPs per token: 2 × 14 × 10<sup>9</sup> = 28 GFLOP. At 150 TFLOPS that is 28 × 10<sup>9</sup> / (150 × 10<sup>12</sup>) ≈ 0.187 ms per token. Compute time equals the 8.6 ms step at n = 8.575 / 0.1867 ≈ 46 tokens. **The knee is at about 46 tokens per step.**

3. *Tokens per round.* E = (1 − 0.75<sup>5</sup>) / (1 − 0.75) = (1 − 0.237) / 0.25 ≈ 3.05 tokens.

4. *Draft time per round.* 4 draft steps × 0.08 × 8.575 ms ≈ 2.74 ms.

5. *While verification is free.* With B requests the verify step carries 5B tokens. For 5B ≤ 46, that is B ≤ 9, the step stays at 8.6 ms and a round takes 8.575 + 2.74 ≈ 11.3 ms. Each request gets 3.05 / 11.3 ≈ 0.27 tokens/ms, against 1 / 8.575 ≈ 0.117 tokens/ms without speculation: **about 2.3x**.

6. *The baseline.* Without speculation a step carries B tokens and stays memory-bound up to B ≈ 46, so the baseline stays at 0.117 tokens/ms per request over the range we need.

7. *Past the knee.* For B > 9 the verify step takes 5B × 0.187 ms ≈ 0.933B ms, so a round takes 0.933B + 2.74 ms. Break-even:

   3.05 / (0.933B + 2.74) = 0.117 → 0.933B + 2.74 = 3.05 × 8.575 ≈ 26.2 → 0.933B ≈ 23.4 → B ≈ 25.

   **Beyond about 25 concurrent requests speculation loses on this model and tier**, under these assumptions. At B = 25 the baseline step carries 25 tokens, still below its knee of 46, so step 6's assumption holds.

**Sanity check.** Compare with Lesson 9's Cloud-tier example. There the knee was 295 tokens and break-even near 176 requests with γ = 3. Here the knee is about 6 times lower (46 tokens), and break-even is about 7 times lower (25 requests): the same shape, scaled by the knee. Two effects would move the real numbers lower still: dequantising 4.9-bit weights adds compute per token, and attention adds compute that grows with context, so both the knee and the break-even arrive earlier.

## Takeaway

Speculation is free until B(γ + 1) reaches the compute knee and becomes a loss a few times later. Low-bit weights on a fast-bandwidth but moderate-compute GPU put the knee at only a few dozen tokens, so a single Workstation GPU should switch speculation off well before it runs out of batch slots.
