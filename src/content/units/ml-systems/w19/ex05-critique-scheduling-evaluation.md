---
course: "ml-systems"
week: 19
kind: "exercise"
order: 5
title: "Critique a scheduling paper's evaluation"
minutes: 9
summary: "A paper claims 40 percent lower mean latency than vLLM's FCFS with a length-predicting scheduler: write the reviewer's paragraph on what its evaluation does not show."
covers:
  - "Choosing metrics that match what a policy can hide"
  - "Load, trace and length-distribution coverage in a scheduling evaluation"
  - "Fair baselines and the hidden costs of a predictor"
chapters:
  - { t: "0:00", title: "The claim and the reviewer's job" }
  - { t: "1:10", title: "Wrong metric: what mean latency hides" }
  - { t: "3:00", title: "One rate, Poisson arrivals and one dataset" }
  - { t: "5:10", title: "Baselines, predictor cost and cache state" }
  - { t: "7:30", title: "The model paragraph and takeaway" }
---

## The problem

A paper proposes a scheduler that predicts each request's output length and runs predicted-short requests first. Its headline result: **40 percent lower mean latency than vLLM's FCFS**, measured with ShareGPT prompts replayed as a Poisson process at **one request rate** on one A100.

Write the review paragraph on the evaluation. This practises the policy trade-offs of [Lesson 19.7](../l07-scheduling-policies/), the metrics of [Lesson 19.8](../l08-goodput-and-queueing/) and the open questions of [Lesson 19.10](../l10-research-frontier/). Aim for five to seven concrete requests, each saying what to measure and why it could change the conclusion.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Which metric does shortest-job-first optimise by construction? Which users pay for that gain, and which metric would show them?</p></details>
<details class="qz"><summary>Hint 2</summary><p>Where on the latency-versus-load curve do scheduling policies differ most, and what does a single rate tell you about that curve? Is Poisson arrival realistic for production traffic?</p></details>
<details class="qz"><summary>Hint 3</summary><p>FCFS is the weakest baseline in a modern engine. Which stronger baselines need no predictor at all? And what does the predictor itself cost, and how wrong can it be?</p></details>

## Worked solution

Take each weakness in turn, then assemble them into one paragraph.

1. **Metric.** Mean latency is exactly what shortest-job-first (SJF, running the shortest job next) minimises, and it is the metric users feel least. Ask for p50 and p99 TTFT, TPOT and goodput at a stated attainment target, plus the **starvation tail**: the p99 latency of the longest requests under the new policy.
2. **Load.** One request rate hides the knee. Ask for a sweep of rates; gains from reordering usually appear only near saturation, and below it every policy looks the same.
3. **Arrivals.** Poisson arrivals understate burstiness. Ask for a production trace such as Azure, BurstGPT or Mooncake.
4. **Lengths and the predictor.** ShareGPT lengths differ from production. Ask for several length distributions, the predictor's accuracy, and results under injected prediction error, since a policy built on predictions must degrade gracefully when they are wrong.
5. **Baselines.** FCFS is a weak baseline. Ask for chunked prefill with a tuned token budget, static priority, and a preemptive multi-level feedback queue (as in FastServe), which approximates shortest-remaining-time-first without any predictor.
6. **Predictor cost.** Ask for the predictor's overhead per request and on which device it runs; a predictor that shares the GPU slows every step.
7. **Cache state.** Ask whether prefix caching was on, because changing the order of requests changes cache hit rates and can explain part of the gain.

**Model paragraph.** *The evaluation reports mean latency, which SJF-style policies minimise by construction; please report p50 and p99 TTFT, TPOT and goodput at a stated attainment target, together with the p99 latency of the longest requests to expose starvation. A single request rate hides where the policy helps; please sweep load through the knee. Poisson replay of ShareGPT understates burstiness and differs from production lengths; please add a production trace and at least one other length distribution, and report predictor accuracy and results under injected prediction error. FCFS is a weak baseline: please compare against chunked prefill with a tuned budget, static priority and a preemptive multi-level queue that needs no predictor. Finally, report the predictor's per-request overhead and device, and whether prefix caching was enabled.*

**Check.** Each sentence names a measurement and a way the headline could shrink. If a request you wrote could not change the conclusion, cut it.

## Takeaway

A scheduling result is only as strong as its weakest choice of metric, load, trace and baseline. Before trusting a gain, ask what the policy hides (the tail, the long requests), where it was measured (one rate or a sweep), and against what (FCFS or the best predictor-free policy).
