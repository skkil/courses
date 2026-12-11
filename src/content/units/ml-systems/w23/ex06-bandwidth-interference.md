---
course: "ml-systems"
week: 23
kind: "exercise"
order: 6
title: "Bandwidth interference with disjoint SMs"
minutes: 8
summary: "A memory-bound vision model and an LLM decode run on disjoint SMs of a Workstation-tier GPU; estimate how much the shared DRAM bandwidth slows the deadline job, and propose mitigations."
covers:
  - "Estimating slowdown from shared memory bandwidth"
  - "Comparing gating, layer slicing and byte budgets as mitigations"
chapters:
  - { t: "0:00", title: "Disjoint SMs, shared memory" }
  - { t: "1:00", title: "How much bandwidth each job wants" }
  - { t: "3:00", title: "The slowdown range" }
  - { t: "4:40", title: "Three mitigations, with their blocking cost" }
  - { t: "6:50", title: "Sanity check" }
---

## The problem

On the Workstation tier (a 24 GB GPU with about 1 TB/s of DRAM bandwidth), two jobs run on disjoint sets of SMs using green contexts ([Lesson 23.4](../l04-mps-mig-green-contexts/)):

| Job | Type | Bytes read | Time alone |
|---|---|---|---|
| Latency-critical (LC) vision model | memory-bound | 300 MB per inference | C = 0.6 ms |
| Best-effort (BE) LLM decode | memory-bound | 8.6 GB per step | streams continuously |

Assume the memory system is shared roughly in proportion to demand, and that the BE model has about 32 layers of equal size.

Produce:

- an estimate of the LC slowdown s, as a range;
- at least two mitigations, each with the blocking it adds to the LC job.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Compute the bandwidth the LC job achieves alone: bytes divided by time. Compare it with the 1 TB/s peak.</p></details>

<details class="qz"><summary>Hint 2</summary><p>The decode step alone would use the whole 1 TB/s. If two streams compete, what is the best share the LC job can expect, and why might it get less?</p></details>

<details class="qz"><summary>Hint 3</summary><p>For gating, the blocking is the length of whatever BE unit is running when the LC job arrives: a full decode step, or one layer of it.</p></details>

## Worked solution

1. **LC bandwidth alone.** 300 MB / 0.6 ms = 500 GB/s, half the peak. The LC job does not saturate DRAM on its own.

2. **BE demand.** The decode step reads 8.6 GB and is memory-bound, so alone it would take 8.6 GB / 1 TB/s = 8.6 ms and use the full 1 TB/s, continuously.

3. **Shared bandwidth.** If the two streams split bandwidth evenly, the LC job gets about 500 GB/s at best, the same as alone. In practice it gets less, because the BE stream keeps many more memory requests outstanding. A plausible range is 300 to 500 GB/s.

4. **Slowdown.** At 500 GB/s the LC inference still takes 0.6 ms; at 300 GB/s it takes 300 MB / 300 GB/s = 1.0 ms. So **s is between 1.0 and about 1.7** (1.0 / 0.6 ≈ 1.67), with no SM contention at all. Green contexts isolate compute, not memory.

5. **Mitigations, with their blocking cost:**
   1. **Gate BE decode steps around LC inferences.** Stop submitting decode steps while an LC job is pending. The LC job then runs alone (s = 1) but may wait for the step in flight: **blocking up to about 8.6 ms**.
   2. **Slice the step by layers.** Yield between layers instead of between steps. One layer of 32 reads about 8.6 / 32 ≈ 0.27 GB and takes about **0.27 ms**, so the blocking falls to roughly the LC job's own length.
   3. **Rate-limit BE bytes while LC jobs are pending.** Give the BE job a byte budget per unit time, as Ripple does on edge devices ([Lesson 23.6](../l06-preemption-from-outside/)), applied here to a discrete GPU. This keeps s near 1 without stopping BE work entirely.
   4. **Batch LC requests.** If several LC inferences can be served together, the model's weights are read once per batch, which amortises the bandwidth they need.

Sanity check. The slowdown cannot exceed what full exclusion of the LC job's traffic would cause, and a 1.7x bound for a job using half the peak alone is consistent with it being squeezed to 30% of the bus. The limiting case agrees too: if the LC job needed only 10% of peak alone, it would barely notice the neighbour, and s would stay near 1.

## Takeaway

Partitioning SMs does not partition memory bandwidth, so a bandwidth-bound neighbour can slow a deadline job by tens of percent with no SM contention at all. The fixes all control the neighbour's memory traffic: stop it, chop it finer, or budget its bytes.
