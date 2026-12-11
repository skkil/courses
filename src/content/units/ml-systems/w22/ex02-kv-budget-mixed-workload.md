---
course: "ml-systems"
week: 22
kind: "exercise"
order: 2
title: "KV budget for a mixed short and long workload"
minutes: 9
summary: "Compute how many requests fit in a GPU's KV pool when 5% of traffic has 64K-token contexts, and how FP8 KV and a separate long-context pool change that."
covers:
  - "Sizing a KV pool from weights, workspace and per-request KV"
  - "Expected concurrency for a mixed workload"
  - "Comparing FP8 KV and separate pools"
chapters:
  - { t: "0:00", title: "The question: 5% long requests" }
  - { t: "1:20", title: "The memory left for KV, and KV per request" }
  - { t: "3:30", title: "Short-only and mixed concurrency" }
  - { t: "6:00", title: "FP8 and a separate pool, and a sanity check" }
---

## The problem

This exercise practises [Lesson 22.2](../l02-the-long-context-cost-model/) and [Lesson 22.12](../l12-long-and-short-together/).

A Cloud-tier GPU (80 GB) serves an 8B BF16 model. Traffic is a mix of short and long requests, and KV is stored in BF16.

| Given | Value |
|---|---|
| GPU memory | 80 GB |
| Weights | 16 GB |
| Activations and workspace | 6 GB |
| KV per token (BF16) | 147,456 B (144 KiB) |
| Short requests | 95% of traffic, 4K-token (4,096) contexts |
| Long requests | 5% of traffic, 64K-token (65,536) contexts |

Answer:

- (a) How many requests fit if all are short?
- (b) What is the expected number of concurrent requests if the mix is admitted at random until memory is full?
- (c) How does FP8 KV change (b), and what would a separate long-context pool do?

## Hints

<details class="qz"><summary>Hint 1</summary><p>Start with the memory left for KV after weights and workspace, then compute KV per short and per long request.</p></details>

<details class="qz"><summary>Hint 2</summary><p>For (b), compute the expected KV per admitted request as a weighted average over the mix, then divide the pool by it.</p></details>

<details class="qz"><summary>Hint 3</summary><p>FP8 halves the bytes of every KV entry, so it halves the expected KV per request.</p></details>

## Worked solution

1. **KV pool.** 80 − 16 − 6 = **58 GB** available for KV.
2. **KV per request.** Short: 4,096 × 147,456 B = 0.604 GB. Long: 65,536 × 147,456 B = 9.66 GB.
3. **(a) All short.** 58 / 0.604 ≈ **96 requests**.
4. **(b) Expected KV per request in the mix.** 0.95 × 0.604 + 0.05 × 9.66 = 0.574 + 0.483 = 1.057 GB. Concurrency: 58 / 1.057 ≈ **55 requests** on average.
5. **What that means.** The 5% of long requests consume 0.483 / 1.057 ≈ **46% of the memory**, and concurrency falls from 96 to 55, a cut of about **43%**.
6. **(c) FP8 KV.** Every entry halves, so expected KV per request is about 0.53 GB and concurrency doubles to about **110 requests** in the mixed case.
7. **(c) Separate pool.** Moving long requests to their own GPUs restores about **96 short requests** per GPU in the short pool (**192** with FP8, since 58 / 0.302 ≈ 192). The long pool can be sized and batched for long requests: smaller batches, chunked prefill, possibly context parallelism. The cost is fragmentation: two pools each need headroom, and the long pool may sit idle between bursts.

Sanity check: a long request is 16 times a short one (65,536 / 4,096), so 5% long requests add 0.05 × 15 = 0.75 short-request equivalents to every admitted request on average. The mix therefore behaves like 1.75 short requests per admission (0.95 + 0.05 × 16 = 1.75), and 96 / 1.75 ≈ 55, matching step 4.

## Takeaway

A small fraction of long requests can take half of the KV memory, so admission, pool sizing and pricing must be based on KV bytes and the tail of the context-length distribution, not on request counts or the mean.
