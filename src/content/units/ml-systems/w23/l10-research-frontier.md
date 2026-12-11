---
course: "ml-systems"
week: 23
kind: "lesson"
order: 10
title: "The research frontier of GPU sharing"
minutes: 8
summary: "Which questions about GPU sharing and preemption are settled, which are contested, and which are open enough to build a research project on?"
covers:
  - "What 2022 to 2026 work has settled about preemption and co-serving"
  - "The two live debates: where priority should live, and whether spatial sharing pays"
  - "Four open problems, and how they connect to Direction A"
chapters:
  - { t: "0:00", title: "Where the field stands" }
  - { t: "0:40", title: "Settled: what the hardware and recent systems give" }
  - { t: "2:20", title: "Contested: where priority should live" }
  - { t: "4:10", title: "Open: tolerance, memory, bandwidth, evaluation" }
  - { t: "7:00", title: "From here to the lab" }
recap:
  - "Settled: time slicing preempts but has no priority, stream and MPS priorities are hints, MIG isolates but cannot follow load, and online/offline LLM co-serving on one GPU works at production scale."
  - "Contested: whether priority belongs in kernels, a GPU OS layer, the submission path or the inference engine, and whether spatial sharing is worth its interference."
  - "Open: using an application's time-varying delay tolerance, reserving and reclaiming memory under deadlines, isolating memory bandwidth, and a shared evaluation benchmark."
  - "Direction A sits on the first open problem: no system yet combines time-varying tolerance, cloud-side GPUs and best-effort LLM work."
---

[Lesson 23.9](../l09-delay-tolerance-direction-a/) showed in a simple model what knowing a job's delay tolerance could be worth. This last lesson steps back and sorts the whole week into three bins: what is settled, what is contested, and what is open. The open bin is where a research project can start.

## Settled: what the hardware and recent systems give

Four statements are now well supported by documentation and by several independent papers:

1. **The built-in menu.** Commodity time slicing preempts quickly but has no priority. Stream priorities and MPS priorities are hints. MIG isolates but cannot follow load ([Lessons 23.3](../l03-time-slicing-stream-priorities/) and [23.4](../l04-mps-mig-green-contexts/)).
2. **Kernel-level preemption on NVIDIA hardware.** It can be brought to around a hundred microseconds by slicing (Hummingbird), or to microseconds by reset on open stacks (REEF) ([Lesson 23.5](../l05-preemption-inside-the-gpu/)).
3. **Online/offline LLM co-serving on one GPU.** With layer-level yielding and careful KV management, it achieves large throughput gains at small online cost (ConServe, Echo, Valve).
4. **Production scale.** Valve shows co-serving working on thousands of GPUs ([Lesson 23.7](../l07-online-offline-co-serving/)).

## Contested: where priority should live

The first debate is about **where the priority mechanism should live**. Each answer has a champion:

| Layer | Systems | Claimed advantage |
|---|---|---|
| Kernels (slicing) | Tally, Hummingbird | bounded blocking on closed hardware |
| GPU OS layer | LithOS | spatial and temporal control together |
| Submission path | TGS, Berth | no change to applications, kernels or drivers |
| Inference engine | ConServe, Valve | knows tokens, layers and KV blocks |

Each claims fewer modifications or better isolation than the others. But evaluations use different baselines and SLO definitions, and none dominates on every axis. So the honest summary is that the question is unresolved, not that one design has won.

The second debate is **whether spatial sharing is worth its interference**. LithOS and Orion say yes, with the right control. Berth's results suggest that disciplined temporal sharing already captures most of the benefit on closed stacks. The worked example in [Lesson 23.6](../l06-preemption-from-outside/) hints at why both can be right: when slack is large, cheap temporal control suffices; when it is small, finer spatial control earns its cost.

<div class="keyidea">The mechanisms for preemption are largely known. What is missing is the information to use them well: how much delay each deadline job can tolerate right now, and how much memory and bandwidth it will need.</div>

## Open: tolerance, memory, bandwidth, evaluation

Four problems remain open. For each, we say what is missing and the closest prior work.

- **Delay-tolerance-aware sharing.** Existing systems treat LC work as "as soon as possible" or give it a fixed SLO. None uses an application-provided, time-varying tolerance (remaining chunk length, robot speed, task phase) to decide co-running, chunk sizes and admission. Ripple converts slack into budgets for CPU tasks on edge devices; Robion orders VLA requests by remaining slack among themselves; Berth uses declared deadlines for LLM engines. The combination, cloud-side, with best-effort LLM work, is unstudied. This is the core of Direction A on the [Research tab](../../research/).
- **Memory under mixed criticality.** Compute preemption is fast; KV and activation memory are not. How much memory to reserve for LC bursts, and how to reclaim it from BE work within a deadline, lacks theory and has only engineering answers (Valve).
- **Bandwidth isolation.** Neither MPS, green contexts nor TPC masks partition DRAM bandwidth. A bandwidth-aware admission rule for co-located inference on data-centre GPUs (Ripple's idea moved off the edge) is open.
- **Evaluation methodology.** Papers report different metrics (tail latency, SLO attainment, miss rate), different BE workloads (training, LLM decode, synthetic GEMMs) and different baselines. A shared benchmark with LC traces from real deadline applications would make results comparable. That would be a contribution in itself.

A note on the second and fourth problems: [Exercise 5](../ex05-critiquing-co-serving-paper/) trains exactly the critical reading that the evaluation problem needs. And Direction B (fleet-level placement) inherits the memory-reservation question, so it matters whichever direction you choose in [Week 37](../../w37/).

## From here to the lab

The week page lists three of these as [open problems](../#open-problems), each with a concrete first experiment: scheduling with time-varying delay tolerance, preemption latency on consumer and workstation GPUs, and reclaiming KV memory within a deadline. You can type notes into each box; they are saved in your browser and collected on the [Research notes](../../notes/) tab.

The lab problems give you the instruments for the first two. You will measure how long a deadline job waits behind best-effort work on your own GPU, compare time slicing, stream priorities, MPS and two gates, and check the measurements against the simulator from Lesson 23.9. Start with [Lab 1](../lab01-setup-and-baselines/).

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2611.25091">Berth</a> (2026 preprint): priority added from outside an unmodified GPU stack by controlling best-effort submission; the nearest baseline for Direction A.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2504.15465">LithOS: An Operating System for Efficient Machine Learning on GPUs</a> (Coppock et al., SOSP 2025): TPC scheduling, kernel atomization, right-sizing and power management.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2611.01067">Ripple</a> (2026 preprint): deadline slack converted into GPU memory-traffic budgets on unified-memory edge devices.</li>
</ul>
