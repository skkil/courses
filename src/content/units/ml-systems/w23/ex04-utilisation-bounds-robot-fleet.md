---
course: "ml-systems"
week: 23
kind: "exercise"
order: 4
title: "Utilisation bounds for a robot fleet on one GPU"
minutes: 10
summary: "Twelve robot policies share one GPU: is the set schedulable with a 50 ms deadline, how many GPUs would it need, and what changes when action chunking stretches the deadline to 500 ms?"
covers:
  - "Applying EDF and rate-monotonic tests to a GPU-sharing problem"
  - "Bounding best-effort chunk length from a worst-case release pattern"
  - "How delay tolerance turns an infeasible design into a feasible one"
chapters:
  - { t: "0:00", title: "The fleet and the two deadlines" }
  - { t: "1:00", title: "Utilisation at a 50 ms deadline" }
  - { t: "3:30", title: "EDF, rate-monotonic and the number of GPUs" }
  - { t: "5:30", title: "Action chunking: 500 ms and the BE share" }
  - { t: "7:30", title: "How long may best-effort chunks be?" }
---

## The problem

Twelve robots each run a policy inference with C = 25 ms on a shared GPU. Assume no slowdown when jobs run alone, and that jobs run one at a time. Use the scheduling tests of [Lesson 23.8](../l08-real-time-scheduling-theory/) and the robot-density reasoning of [Lesson 23.9](../l09-delay-tolerance-direction-a/).

| Case | Each robot needs a result every | Deadline |
|---|---|---|
| (a) one inference per control period | 50 ms | 50 ms (equal to period) |
| (b) action chunking | 500 ms | 500 ms (equal to period) |

Produce:

- (a) whether the set is schedulable on one GPU under EDF and under rate-monotonic (RM), and the minimum number of GPUs;
- (b) the fraction of the GPU left for best-effort (BE) work, and how long a non-preemptible BE chunk may be, both when all twelve requests arrive together and when they are spread evenly.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Compute total utilisation Σ C/T first. No scheduler can run more than 100% of one GPU.</p></details>

<details class="qz"><summary>Hint 2</summary><p>When all tasks have the same period, the periods are harmonic, and fixed priorities can reach utilisation 1, even though the Liu and Layland bound is lower. The bound is sufficient, not necessary.</p></details>

<details class="qz"><summary>Hint 3</summary><p>For the chunk bound, find the release pattern that makes the last robot wait longest, add one BE chunk of blocking, and require the result to be within 500 ms.</p></details>

## Worked solution

1. **Utilisation at a 50 ms deadline.** U = 12 × 25 / 50 = **6**. This is six times what one GPU can do, so the set is **infeasible on one GPU under any policy**, EDF included.

2. **How many GPUs, EDF.** EDF schedules any set with U ≤ 1 per GPU, so 12 robots need at least ⌈6⌉ = **6 GPUs**, two robots per GPU at U = 2 × 25/50 = 1.0.

3. **How many GPUs, RM.** The Liu and Layland bound for two tasks is 0.828, and 1.0 exceeds it, so the bound test is inconclusive. But both tasks on a GPU have the same 50 ms period (harmonic periods), and then fixed priorities also reach U = 1: the first job finishes at 25 ms and the second at exactly 50 ms. So **RM also needs 6 GPUs in theory**. With periods that are not harmonic, RM could need more GPUs than EDF. In both cases the margin is zero: any jitter or slowdown causes misses, so a real design needs either faster inference, batching of the two robots' requests, or more GPUs, up to one robot per GPU (12 GPUs at U = 0.5).

4. **Utilisation with action chunking.** U = 12 × 25 / 500 = **0.6**, so under EDF (Σ U ≤ 1) **40% of the GPU remains for BE work**.

5. **Chunk bound, synchronised arrivals.** In the worst case all twelve requests arrive together. The last one under EDF finishes after 12 × 25 = 300 ms of LC work, plus at most one BE chunk Q that was already running. Requiring 300 + Q ≤ 500 gives **Q ≤ 200 ms**, minus jitter and a safety margin.

6. **Chunk bound, evenly spread arrivals.** Requests then arrive 500 / 12 ≈ 41.7 ms apart. Each takes 25 ms, which is less than the gap, so a new request finds at most one LC job in progress. The worst case is Q of blocking, then up to 25 ms for the job in progress, then its own 25 ms: Q + 50 ≤ 500, so **Q ≤ 450 ms**, minus margin.

Sanity check. Lesson 23.9's density estimate gives the same picture from the other side: at a 500 ms deadline a 25 ms inference has utilisation 0.05 per robot, so one GPU could take up to 20 robots under EDF, and 12 robots use 60%. And a chunk bound of hundreds of milliseconds means that whole prefill passes of a BE LLM can run unsliced ([Exercise 2](../ex02-best-effort-chunk-size/) needed layer-level yielding only because its slack was 3 ms).

## Takeaway

Longer delay tolerance turned an infeasible design (six GPUs with zero margin) into one with 40% spare capacity on a single GPU and best-effort chunks long enough to need no kernel slicing at all. Before buying preemption machinery, check how much slack the deadline job really has.
