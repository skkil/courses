---
course: "ml-systems"
week: 19
kind: "exercise"
order: 3
title: "Resume cost: recompute, swap or prefix-cache hit"
minutes: 8
summary: "A preempted request resumes 2 s later: what does it cost to recompute its KV, to swap it, and to recompute with prefix caching, and when would you recompute anyway?"
covers:
  - "KV size of a long context in bytes"
  - "Recompute, swap and expected prefix-cache costs on the cloud tier"
  - "System reasons to prefer recompute despite the arithmetic"
chapters:
  - { t: "0:00", title: "The question: one victim, three ways back" }
  - { t: "1:00", title: "How big is the cache to move" }
  - { t: "2:20", title: "Recompute, swap and the prefix-cache expectation" }
  - { t: "4:40", title: "When recompute wins anyway" }
  - { t: "6:40", title: "Check and takeaway" }
---

## The problem

On the **cloud tier**, an 8B model in BF16 runs on an H100. All values are estimates:

| Quantity | Value |
|---|---|
| KV per token | 128 KiB (131,072 bytes) |
| R_prefill | 30,000 tokens/s |
| Host link bandwidth | 50 GB/s |
| Victim's context (prompt plus generated tokens) | 6,000 tokens |
| Time until it resumes | 2 s |
| Probability its blocks survive 2 s in the prefix cache's free queue | 0.7 |

This practises [Lesson 19.6](../l06-preemption-recompute-swap/). Produce:

1. the resume cost by recompute and by swap;
2. the expected recompute cost with prefix caching;
3. a list of situations in which you would choose recompute anyway.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Start with the KV size: 6,000 tokens × 131,072 bytes. Keep both MiB and GB (10⁹ bytes) in mind, because link bandwidths are quoted in GB/s.</p></details>
<details class="qz"><summary>Hint 2</summary><p>Swap moves the cache twice: out at preemption and back at resume. Recompute is a prefill of all 6,000 tokens.</p></details>
<details class="qz"><summary>Hint 3</summary><p>With prefix caching, recompute costs nothing if the blocks survive (probability 0.7) and the full prefill otherwise. Take the expectation.</p></details>

## Worked solution

1. **KV size.** 6,000 × 131,072 B = 786,432,000 B = **750 MiB ≈ 0.79 GB**.

2. **Recompute.** The resumed request is prefilled again: 6,000 / 30,000 tokens/s = **0.2 s of GPU time**. This time is not free for others: those prefill tokens occupy the step budget and lengthen everyone else's steps.

3. **Swap.** The cache crosses the link twice: 2 × 0.786 GB / 50 GB/s ≈ **31 ms of transfer** (about 16 ms each way). Transfers can overlap with compute on a separate copy stream, so the GPU cost can be near zero, but the request needs **0.79 GB of host memory** while it waits.

4. **Recompute with prefix caching.** With probability 0.7 the blocks are still cached and the resume is a cache hit costing about nothing; with probability 0.3 they were evicted and the full 0.2 s is paid. Expected cost = 0.3 × 0.2 s = **60 ms**.

5. **Compare.** Swap is still cheapest in GPU time, but prefix caching narrows the gap from about 6× (200 ms against 31 ms) to about **2×** (60 ms against 31 ms).

6. **When to recompute anyway.**
   1. **The host link or host memory is shared.** Weight or KV offloading ([Week 14](../../w14/), [Week 20](../../w20/)) or other GPUs on the same PCIe root complex compete for the same bandwidth; swap traffic slows them.
   2. **Preemption is rare.** A swap path needs a pinned host pool, copy streams and bookkeeping; if it runs once an hour, its complexity and reserved memory do not pay.
   3. **Contexts are short.** A context of a few hundred tokens is recomputed within a single chunk of one step, which costs less than managing a swap.
   4. **The prefix cache hit rate is high.** As step 4 shows, a high survival probability makes expected recompute cost approach swap cost with none of its machinery.

**Sanity check.** The break-even link bandwidth of Lesson 19.6 is 2 × b × R = 2 × 131,072 × 30,000 ≈ 7.9 GB/s. Our link (50 GB/s) is about 6.4 times faster, which matches the ratio of recompute to swap time (0.2 s / 31 ms ≈ 6.4), as it must, because both compare the same two rates.

## Takeaway

Per preemption, moving bytes over a fast link beats recomputing them, but prefix caching turns recompute into an expected cost that is often close, and recompute keeps the system simple and the link free. If preemption is frequent enough for this choice to matter, fix admission first.
