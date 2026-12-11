---
course: "ml-systems"
week: 19
kind: "exercise"
order: 2
title: "Choose a token budget from a TPOT target"
minutes: 9
summary: "What is the largest per-step token budget that keeps every step within a TPOT target, what TTFT does a long prompt then see, and what happens if you double the budget?"
covers:
  - "Solving the step-time model for the largest safe budget"
  - "TTFT of a chunked prompt at two budgets"
  - "Why budgets above N* trade other users' TPOT for little TTFT"
chapters:
  - { t: "0:00", title: "The question and the given numbers" }
  - { t: "1:10", title: "Solving the step-time model for N" }
  - { t: "3:00", title: "TTFT of a 6,000-token prompt" }
  - { t: "5:10", title: "Doubling the budget: who pays" }
  - { t: "7:30", title: "Check with N* and the takeaway" }
---

## The problem

On the **workstation tier** (a 24 GB GPU with about 1 TB/s), an 8B model with 8-bit weights (about 8 GB) has these characteristics (all estimates):

| Quantity | Value |
|---|---|
| Weight streaming time W/BW | 8 ms |
| Fixed overhead per step c | 1.5 ms |
| Prefill throughput R_prefill | 8,000 tokens/s |
| TPOT SLO | 40 ms |
| Requests decoding | 20 |

This practises the step-time model of [Lesson 19.3](../l03-chunked-prefill/):

<div class="formula">c + max(W/BW, N/R) ≤ TPOT_SLO</div>

Produce:

1. the largest per-step token budget N that keeps every step within the TPOT SLO;
2. the TTFT of a 6,000-token prompt that is the only prefill, ignoring queueing;
3. what changes, for the new request and for the 20 decoding requests, if you double the budget.

## Hints

<details class="qz"><summary>Hint 1</summary><p>A budget large enough to matter is above N&#42;, so the max is N/R. Solve c + N/R = 40 ms for N. Remember that the 20 decode tokens are part of the budget.</p></details>
<details class="qz"><summary>Hint 2</summary><p>The prompt gets what the decodes leave: N − 20 tokens per step. Count the full steps, then compute the last, smaller step separately.</p></details>
<details class="qz"><summary>Hint 3</summary><p>Above N&#42;, prefill time is proportional to the number of prompt tokens however you slice them, so a bigger chunk barely changes the total; it only makes each step, and so every other user's TPOT, longer.</p></details>

## Worked solution

1. **Largest safe budget.** Above N&#42;, step time is c + N/R. Require it to be at most the SLO:

   1.5 ms + N / 8,000 tokens/s ≤ 40 ms, so N ≤ (0.040 − 0.0015) s × 8,000 tokens/s = **308 tokens per step**, including the decode tokens. A full step then takes 1.5 + 308/8 = 40.0 ms.

2. **Chunk size.** With 20 requests decoding, each step carries 20 decode tokens, leaving 308 − 20 = 288 tokens for the prompt.

3. **TTFT of the 6,000-token prompt.** 6,000 / 288 = 20.8, so 21 steps: 20 full steps carry 20 × 288 = 5,760 tokens, and the last step carries the remaining 240 tokens plus 20 decodes, 260 tokens in all.
   - Full steps: 20 × 40.0 ms = 800 ms.
   - Last step: 1.5 ms + max(8 ms, 260 / 8,000 s = 32.5 ms) = 34.0 ms.
   - **TTFT ≈ 0.83 s** (834 ms) plus any queueing.

4. **Double the budget to 616 tokens.**
   - Step time: 1.5 ms + 616 / 8,000 s = 1.5 + 77 = **78.5 ms**, almost twice the 40 ms SLO. Every one of the 20 running requests now misses its TPOT target while the prompt is being processed.
   - Chunk: 616 − 20 = 596 tokens. 6,000 / 596 = 10.07, so 11 steps: 10 full steps (5,960 tokens) at 78.5 ms = 785 ms, then 40 tokens plus 20 decodes = 60 tokens, which is below the weight floor: 1.5 + max(8, 7.5) = 9.5 ms.
   - **TTFT ≈ 0.79 s** (795 ms): only about 40 ms better than with the safe budget.

5. **Why so little gain?** N&#42; = R × W/BW = 8,000 × 0.008 = **64 tokens**. Both budgets are far above N&#42;, where every prompt token costs 1/R = 0.125 ms whatever the chunk size. The 6,000 tokens cost about 750 ms of compute either way; doubling the budget only removes about ten copies of the 1.5 ms overhead and of the decode tokens' share.

**Sanity check.** The total compute for the prompt alone is 6,000 / 8,000 = 0.75 s, and both TTFTs (0.83 and 0.79 s) are a little above it, as they must be (overhead and decode tokens add time). The difference between them (about 40 ms) is close to the overhead and decode share saved by taking 10 fewer steps: 10 × (1.5 ms + 20 / 8,000 s) = 40 ms.

## Takeaway

Set the token budget from the TPOT target, not from TTFT: above N&#42;, a bigger budget barely shortens a long prompt's first token but lengthens every other user's inter-token gap. Budgets below N&#42; waste free compute; budgets above the TPOT-derived limit break everyone else's SLO.
