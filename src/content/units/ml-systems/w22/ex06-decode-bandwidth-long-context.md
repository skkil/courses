---
course: "ml-systems"
week: 22
kind: "exercise"
order: 6
title: "Decode speed with three 128K-token requests"
minutes: 10
summary: "Estimate decode step time and tokens per second for one and three 128K-token requests on the Cloud tier, then with FP8 KV and with Quest-style selective reads."
covers:
  - "Bandwidth-bound decode with per-request KV reads"
  - "How storage format and read selection change speed and capacity"
chapters:
  - { t: "0:00", title: "The question" }
  - { t: "1:00", title: "Bytes per step: weights once, KV per request" }
  - { t: "3:00", title: "Batch 1 and batch 3 in BF16" }
  - { t: "5:30", title: "FP8 KV and Quest-style reads" }
  - { t: "8:30", title: "Sanity check and what combines" }
---

## The problem

This exercise practises [Lesson 22.2](../l02-the-long-context-cost-model/) and [Lesson 22.8](../l08-quantisation-and-sparse-reads/).

On the Cloud tier, an 8B BF16 model serves B concurrent requests, each at 128K tokens of context.

| Given | Value |
|---|---|
| GPU | H100 SXM, 80 GB, 3.35 TB/s |
| Weights | 16 GB (BF16) |
| KV per request at 128K | 19.3 GB (BF16) |
| Decode | memory-bound: step time = bytes read / bandwidth |

Answer:

1. The decode step time, the tokens per second per request, and the system tokens per second for B = 1 and B = 3.
2. How FP8 KV changes these numbers and the maximum B.
3. How Quest-style selection that reads 1/8 of the pages (BF16 storage) changes them.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Per step the GPU reads the weights once, whatever B is, and each request's whole KV cache.</p></details>

<details class="qz"><summary>Hint 2</summary><p>Tokens per second per request is 1 / step time; system tokens per second is B times that.</p></details>

<details class="qz"><summary>Hint 3</summary><p>FP8 halves both what is stored and what is read. Quest reads 1/8 but stores everything, so it changes speed, not capacity.</p></details>

## Worked solution

1. **Bytes per step.** 16 GB of weights plus 19.3 GB of KV per request.
2. **B = 1.** (16 + 19.3) GB / 3.35 TB/s ≈ **10.5 ms**, about **95 tokens/s**.
3. **B = 3.** (16 + 58.0) GB / 3.35 TB/s ≈ **22.1 ms**, about **45 tokens/s per request** and **136 system tokens/s**. Memory is 16 + 58 = 74 GB, nearly full, so B = 3 is also the capacity limit.
4. **FP8 KV, B = 3.** KV is 9.7 GB per request: (16 + 29.0) GB / 3.35 TB/s ≈ **13.4 ms**, about **75 tokens/s per request** and **223 system tokens/s**. Memory now allows about **six** requests ((80 − 16) / 9.7 ≈ 6.6, minus workspace).
5. **Quest-style reads of 1/8, BF16, B = 3.** Each request reads about 2.4 GB per step: (16 + 7.2) GB / 3.35 TB/s ≈ **6.9 ms**, about **144 tokens/s per request**. But memory still caps B at **3**, because nothing was deleted.
6. **The combination.** FP8 storage plus selective reads gives both more concurrency and faster steps. With six FP8 requests reading 1/8 of their pages each, a step reads 16 + 6 × 1.2 ≈ 23.2 GB, again about 6.9 ms, for about 865 system tokens/s.

Sanity check: at B = 1 the KV read (19.3 GB) already exceeds the weight read (16 GB), so the step is a little over twice the weights-only time of 16 / 3.35 ≈ 4.8 ms, as Lesson 22.2 found. Each extra BF16 request adds 19.3 / 3.35 ≈ 5.8 ms, so from B = 1 to B = 3 the step should grow by about 11.5 ms (10.5 to 22.1 ms), which it does. (The original course text gave 224 system tokens/s and 145 tokens/s per request for steps 4 and 5; recomputed, they are 223 and 144.)

## Takeaway

Storage format and read selection are complementary: quantisation raises capacity and speed by a constant factor, selective reads raise speed without raising capacity, and only together do they buy both.
