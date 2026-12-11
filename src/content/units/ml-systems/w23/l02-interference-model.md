---
course: "ml-systems"
week: 23
kind: "lesson"
order: 2
title: "Slowdown, blocking and jitter: a model of interference"
minutes: 7
summary: "How can we write the response time of a deadline job on a shared GPU as a few terms, so that every sharing mechanism can be compared on the same scale?"
covers:
  - "The response-time model R = s·C + B + J and what each term means on a GPU"
  - "Which term each sharing mechanism shrinks and which it inflates"
  - "A numeric preview of the four sharing styles for a 30 Hz policy"
chapters:
  - { t: "0:00", title: "The question from Lesson 1, made precise" }
  - { t: "1:00", title: "Four terms: C, s, B and J" }
  - { t: "2:50", title: "Each mechanism trades the terms differently" }
  - { t: "4:10", title: "Worked preview: one policy, four sharing styles" }
  - { t: "5:40", title: "Measuring each term on your GPU" }
  - { t: "6:30", title: "Recap" }
recap:
  - "The response time of a latency-critical job on a shared GPU is R = s·C + B + J: slowed execution plus blocking plus jitter."
  - "Slowdown s comes from sharing SMs, memory bandwidth, L2 cache and PCIe while both jobs run; blocking B is waiting for work that cannot be interrupted."
  - "Time slicing keeps s near 1 but interleaves slices of other work; spatial sharing removes most blocking but raises s; preemption attacks B; gating removes both at the cost of best-effort throughput."
  - "Every system in this week is a way to shrink one term without inflating another."
---

[Lesson 23.1](../l01-why-share-a-gpu/) ended with a question: when a deadline job is released onto a busy GPU, how long until it runs, and how fast does it run? This lesson turns that question into a formula with four terms. Once you have it, every mechanism in the rest of the week becomes a statement about which term it shrinks.

## Four terms: C, s, B and J

The response time R of a latency-critical (LC) job is the time from its release (when it becomes ready) to its completion. On a shared GPU it decomposes into three contributions:

<div class="formula">R<sub>LC</sub> = s · C<sub>LC</sub> + B + J</div>

Each symbol has a concrete meaning on a GPU:

- **C<sub>LC</sub>** is the job's exclusive execution time: how long it takes with the GPU to itself. You measure it alone.
- **s ≥ 1** is the slowdown while the job runs concurrently with best-effort (BE) work. Its causes are contention for SMs, memory bandwidth, L2 cache and the PCIe link. Under pure time slicing, s is replaced by the alternation pattern of [Lesson 23.3](../l03-time-slicing-stream-priorities/).
- **B** is blocking: time the job waits for something it cannot interrupt. Examples are a BE kernel already occupying the SMs, a BE time slice in progress, or a non-preemptible DMA (direct memory access) transfer.
- **J** is release and launch jitter: host-side scheduling delay, kernel launch latency and synchronisation.

The deadline is met when R ≤ D, where D is the job's deadline relative to its release. For a periodic job with no other constraint, D equals the period.

## Each mechanism trades the terms differently

The reason this model is useful is that no mechanism makes all terms small at once. Each one moves cost from one term to another:

| Mechanism | s (slowdown) | B (blocking) | Price paid |
|---|---|---|---|
| Time slicing between processes | about 1 while running, but the job alternates with BE slices | up to one slice | LC takes about twice its exclusive time |
| Spatial sharing (MPS, green contexts) | above 1, set by shared bandwidth and cache | near 0 | interference you cannot schedule away |
| Preemption mechanisms | about 1 | bounded by preemption latency | engineering, lost or saved BE work |
| Gating (do not submit BE work while LC needs the GPU) | 1 | at most one BE kernel already in flight | BE throughput while LC runs |

Read the table as a set of trade-offs, not a ranking. The best choice depends on how large C is relative to D, which is the theme of [Lesson 23.8](../l08-real-time-scheduling-theory/).

<div class="keyidea">Keep R = s·C + B + J in view all week. Every system you will meet is a way to shrink one of these terms without inflating another.</div>

## Worked preview: one policy, four sharing styles

To make the table concrete, take the 30 Hz policy from Lesson 23.1. The inputs are illustrative values, the same defaults the [Lab 4 simulator](../lab04-sharing-simulator/) uses:

- LC job: C = 8 ms, period and deadline D = 33.3 ms, jitter J = 1 ms.
- BE work: kernels of 1.5 ms each that cannot be interrupted.
- Time slicing: slice q = 2 ms, switch cost δ = 0.1 ms.
- Co-running slowdown: s = 1.8.

Now we evaluate R for each style, worst case where it matters.

1. **Alone.** R = 8 + 0 + 1 = 9 ms.
2. **Gating (yield).** BE work stops submitting, but a kernel already running must finish: B ≤ 1.5 ms, s = 1. R ≤ 8 + 1.5 + 1 = 10.5 ms.
3. **Co-running (MPS-like).** No blocking, but s = 1.8: R = 1.8 × 8 + 1 = 15.4 ms.
4. **Time slicing.** The job waits up to one BE slice (2 ms), then needs ⌈8 / 2⌉ = 4 slices of its own, separated by 3 BE slices of 2 ms with two switches each. R ≈ 2 + 8 + 3 × (2 + 0.2) + 0.1 + 1 = 17.7 ms.

All four meet a 33.3 ms deadline in this worst case. But the margins differ a lot, from 22.8 ms for gating to 15.6 ms for time slicing. The margin is what absorbs execution-time jitter and unlucky alignment. It is also what a smarter scheduler could hand to BE work.

What the formula does not show yet is throughput. Gating gives BE work nothing while the LC job runs; co-running lets BE work continue at reduced speed. That is why the measured trade-off in [Lesson 23.9](../l09-delay-tolerance-direction-a/) is a curve, not a single winner.

## Measuring the terms

The model is only useful if you can estimate each term on your own hardware. The lab harness records two numbers for every LC job. The start delay is the time from release until a tiny probe kernel, launched first, has completed on the GPU. The response time runs from release to completion. From those:

- **C** is the median of (response − start delay) with no BE work running.
- **B + J** is the start delay under sharing: how long the LC job waited before it reached the GPU.
- **s** is the median of (response − start delay) under sharing, divided by C.

[Lab 1](../lab01-setup-and-baselines/) measures C, and [Lab 2](../lab02-time-slicing-and-priorities/) reads B off the start-delay distribution.

Next, we look at the mechanism every GPU already has: time slicing between processes, and stream priorities within one.
