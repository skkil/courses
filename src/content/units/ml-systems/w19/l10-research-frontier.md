---
course: "ml-systems"
week: 19
kind: "lesson"
order: 10
title: "The research frontier in engine scheduling"
minutes: 8
summary: "What is settled in engine scheduling, what recent work has added and where it falls short, and which questions are still open?"
covers:
  - "What every modern engine now does by default"
  - "Recent work on interference, migration, fairness, unknown lengths and co-serving, with its limits"
  - "The contested questions and the open problems this week leaves"
chapters:
  - { t: "0:00", title: "From design choices to defaults" }
  - { t: "1:00", title: "Settled: what every engine does" }
  - { t: "2:10", title: "Recent work and where it falls short" }
  - { t: "5:10", title: "Contested questions" }
  - { t: "6:10", title: "Open problems and research Direction B" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Iteration-level batching with a token budget, chunked prefill, recompute preemption, goodput under TTFT and TPOT SLOs, and CPU-GPU overlap of scheduling are now standard."
  - "Recent systems attack interference (disaggregation, intra-device overlap), imbalance (migration), unfairness (VTC), unknown lengths (ranking, feedback queues) and idle capacity (co-serving online and offline work)."
  - "Whether chunked prefill or disaggregation is the better default, whether length prediction is reliable, and where fairness belongs are still contested."
  - "Goodput-optimal scheduling with unknown lengths and several SLO classes, admission under uncertain KV growth, and cache-aware SLO-aware scheduling are open."
---

Over the past nine lessons, ideas that were research papers a few years ago became the default code paths of vLLM and SGLang. This lesson sorts the field into what is settled, what recent work has added and where it stops, what is still argued about, and what nobody has solved. It ends with the open problems that you can take up on the week page, one of which is the engine-level half of the course's research Direction B.

## Settled: what every engine does

These are no longer design choices; a new engine that lacked them would not be taken seriously.

- **Iteration-level batching with a token budget** ([Lesson 19.2](../l02-continuous-batching/)).
- **Chunked prefill** with decode-first steps ([Lesson 19.3](../l03-chunked-prefill/)).
- **Recompute preemption** ([Lesson 19.6](../l06-preemption-recompute-swap/)).
- **Goodput under TTFT and TPOT SLOs** as the accepted metric in papers ([Lesson 19.8](../l08-goodput-and-queueing/)).
- **CPU-GPU overlap of scheduling**: SGLang's overlap loop and vLLM's async scheduling ([Lesson 19.5](../l05-sglang-scheduler/)).

## Recent work and where it falls short

Each item below names what the work contributes and where it stops. Read the limits as research opportunities.

**Removing interference.**

- *Sarathi-Serve* (OSDI 2024) made stall-free chunked prefill the default design. Its token budget is set offline from a TPOT target; it does not adapt to the traffic mix.
- *DistServe* (OSDI 2024) and *Splitwise* (ISCA 2024) argue that interference is better removed by **disaggregation**, running prefill and decode on separate GPUs. The cost moves to KV transfer and to balancing two pools ([Week 27](../../w27/)).
- *NanoFlow* (OSDI 2025) and *POD-Attention* (ASPLOS 2025) overlap compute-bound and memory-bound work inside one device. This changes our step-time model: a mixed step can cost **less** than the max of its parts, because the two kinds of work use different units at the same time.

**Balancing and fairness.**

- *Llumnix* (OSDI 2024) migrates running requests between instances to balance load and reduce preemption, treating scheduling as a cluster problem rather than a per-engine one.
- *VTC* (OSDI 2024) gives tenants fairness with a proven bound ([Lesson 19.7](../l07-scheduling-policies/)). It does not address mixed latency classes: two tenants can be treated fairly while one of them needs 200 ms TTFT and the other can wait a minute.

**Unknown lengths and user experience.**

- *Learning to rank* (NeurIPS 2024) and *FastServe* attack unknown output lengths, by prediction and by feedback queues respectively. Their robustness to a shift in the traffic distribution is largely untested.
- *Andes* (Liu et al., 2024) schedules for streaming quality of experience, whether tokens arrive faster than a user reads, instead of raw TPOT. A stream that is already ahead of the reader can be slowed down to help someone else.

**Using idle capacity.**

- Co-serving online and offline work on one instance (*ConServe*, arXiv 2410.01228; *Echo*, arXiv 2504.03651; *BlendServe*, arXiv 2411.16102) and at production scale (*Valve*, arXiv 2604.07874) treats best-effort batch requests as filler for capacity that interactive traffic leaves idle.

**Tools.**

- *Vidur* (MLSys 2024) is a calibrated simulator for exploring these policies without GPUs. The simulator you build in this week's lab is a small cousin; you will calibrate Vidur itself in [Week 38](../../w38/).

<div class="keyidea">The settled core treats every request the same way. The frontier is about requests that differ: in length (unknown until the end), in urgency (several SLO classes), in what is cached, and in whether they can wait (online versus offline work).</div>

## Contested questions

Three questions have serious work on both sides:

1. **Chunked prefill or disaggregation as the default at scale?** Chunking keeps one pool and no KV transfer; disaggregation removes interference entirely but adds transfer cost and a balancing problem.
2. **Is length prediction reliable enough to schedule on?** A wrong prediction can starve a long request or let a short one wait behind it, and evaluations rarely inject prediction error.
3. **Does fairness belong in the engine or in the gateway?** The engine sees KV usage and step costs; the gateway sees tenants, quotas and the whole fleet ([Week 8](../../w08/)).

## Open problems and research Direction B

Three problems remain open:

- **Goodput-optimal scheduling under unknown lengths with several SLO classes.** Engines offer FCFS or a static priority. What policy maximises the batch work served while interactive requests keep their attainment, and how does it degrade with prediction error?
- **Admission control that accounts for future KV growth with calibrated uncertainty.** vLLM reserves the full input, SGLang a decaying fraction of the maximum output ([Lesson 19.5](../l05-sglang-scheduler/)); neither uses a distribution of remaining lengths.
- **Schedulers that know the cost of a cache miss**, so that they are cache aware and SLO aware at once instead of trading one for the other.

The first one is the engine-level half of research Direction B: placing offline and batch inference onto online serving capacity without hurting the online users (see the [Research tab](../../research/)). The week page states the first two as [open problems](../#open-problems), each with the closest prior work and a concrete first experiment, and gives you a box to keep notes in.

The first experiment of each open problem runs on the simulator. So the lab comes next: Lab 19.1 sets up the trace and the calibration numbers that every later problem uses.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2410.01228">ConServe: Harvesting GPUs for Low-Latency and High-Throughput Large Language Model Serving</a> (arXiv 2024): co-serving online and offline requests on one instance with preemption; prior work for gap w19-1.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2604.07874">Valve</a> (arXiv 2026): production-scale co-location of online and offline inference; read its scheduling and evaluation sections for Direction B.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2405.05465">Vidur: A Large-Scale Simulation Framework for LLM Inference</a> (Agrawal et al., MLSys 2024): profile-calibrated simulation of schedulers and configurations.</li>
<li><span class="tag">Paper</span><b>Andes: Defining and Enhancing Quality-of-Experience in LLM-Based Text Streaming Services</b> (Liu et al., arXiv 2024): scheduling for how users read streamed tokens rather than raw TPOT.</li>
</ul>
