---
course: "ml-systems"
week: 20
kind: "exercise"
order: 5
title: "Review the evaluation of an eviction-policy paper"
minutes: 9
summary: "Write the critical paragraph a reviewer would write about a paper that evaluates a new prefix-cache eviction policy at a single cache size on synthetic sessions."
covers:
  - "What a convincing cache-policy evaluation must show"
  - "Baselines, metrics and traces for prefix caching"
  - "Side effects a policy can have on tail latency and isolation"
chapters:
  - { t: "0:00", title: "The claim: 41 to 58 percent, 35 percent faster" }
  - { t: "1:00", title: "What one cache size hides" }
  - { t: "3:00", title: "Workloads, baselines and metrics" }
  - { t: "6:00", title: "Costs, tiers and isolation" }
  - { t: "8:00", title: "The model paragraph" }
---

## The problem

This exercise practises [Lesson 20.5](../l05-vllm-hashed-blocks/), [Lesson 20.6](../l06-radix-trees-and-slots/), [Lesson 20.7](../l07-eviction-hit-rate-curves/) and [Lesson 20.8](../l08-fetch-or-recompute/), and the lab's methods.

A paper claims that a new eviction policy raises the prefix hit rate from 41 to 58 percent and cuts mean TTFT by 35 percent. The evaluation uses synthetic multi-turn sessions and a single cache size.

Write the critical paragraph of a review: what is missing or misleading, and what the authors should add to make the claim convincing.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Think about the hit-rate curve from Lesson 20.7. Where on that curve can a policy make a difference, and where can it not?</p></details>
<details class="qz"><summary>Hint 2</summary><p>Ask what the baseline is, how hits are counted, and which workloads the result depends on. Compare with Lab 3, where the gap between policies ranged from 9.5 points to almost zero depending on size.</p></details>
<details class="qz"><summary>Hint 3</summary><p>A mean hides tails, and a policy has a cost per step. With several tiers, the value of keeping a block depends on bandwidth. And sharing has a security side.</p></details>

## Worked solution

A model answer, organised as the points a strong review makes.

1. **A single cache size hides everything.** Show hit rate against cache size, and state the size relative to the working set. A policy may only help near the knee, or only below it; Lab 3 found tail-first ordering worth 9.5 points at 8 blocks and under 0.1 point from 256 blocks on the same trace.
2. **Count hits the way they save work.** Report token hit rate counted as consecutive prefix hits from the start of each prompt, not per-block hits, which overstate the benefit because a block after a miss is useless.
3. **Synthetic sessions encode the authors' assumptions.** Turn counts, think times and interleaving decide reuse distances. Add public traces (Mooncake's hashed blocks, BurstGPT sessions) and show how sensitive the result is to session interleaving.
4. **Use strong baselines.** Compare against LRU with tail-first ordering (vLLM's default) and leaf-only LRU on a radix tree (SGLang), not plain FIFO or plain LRU. Much of a claimed gain can be what those engines already do.
5. **Report tails and goodput, not only the mean.** Give p50 and p99 TTFT and goodput at an SLO. A policy can raise mean hits while starving rare prompts, whose TTFT gets worse.
6. **Account for the policy's own cost.** Report its metadata size and CPU time per scheduler step; a policy that needs a global scan or per-block statistics can cost more than it saves at high request rates.
7. **State the bandwidths in multi-tier settings.** A policy that keeps long prefixes is only better when recompute is expensive relative to fetch (Lesson 20.8). The answer differs between an entry GPU (break-even near 0.2 GB/s) and an H100 (near 4 GB/s), so the hardware must be specified.
8. **Check isolation.** Does the policy create stronger timing signals between tenants, for example by keeping one tenant's popular prefixes resident longer? Evaluate with and without per-tenant cache salts.

A compact version of the paragraph: "The evaluation at a single cache size on synthetic sessions cannot support a general claim. Please report token prefix hit rate against cache size relative to the working set, on public traces such as Mooncake and BurstGPT, against tail-first LRU and radix-tree leaf LRU baselines; give p50 and p99 TTFT and goodput at an SLO rather than only the mean; report the policy's per-step overhead; state tier bandwidths for any multi-tier result; and discuss whether the policy strengthens cross-tenant timing signals."

**Sanity check.** Each point should map to a way the 41-to-58-percent number could be true and still not matter: the size sits where any policy helps; hits are counted per block; the synthetic workload is unusually favourable; the baseline is weak; the mean hides a worse tail; overhead eats the gain; the hardware makes recomputation cheap; or the policy leaks. A review that covers all eight leaves no such escape.

## Takeaway

A cache policy is only as good as the curve, workload, baseline and metric it is measured with; always ask for the full hit-rate curve on real traces against the strongest deployed baseline, with tails and costs reported.
