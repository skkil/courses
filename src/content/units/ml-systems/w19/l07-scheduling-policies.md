---
course: "ml-systems"
week: 19
kind: "lesson"
order: 7
title: "Who goes first: scheduling policies"
minutes: 9
summary: "In what order should an engine serve competing requests when nobody knows how long each answer will be?"
covers:
  - "FCFS, priority, SJF, feedback queues, fair share, cache-aware and deadline policies"
  - "Why SRPT minimises mean latency, and why LLM serving breaks its assumptions"
  - "Prediction, preemptive feedback and fairness as three responses"
  - "What vLLM and SGLang actually ship"
chapters:
  - { t: "0:00", title: "Two requests, two orders, mean latency 21 s or 12 s" }
  - { t: "1:30", title: "Seven policies and what each needs" }
  - { t: "3:40", title: "SRPT and why LLMs break it" }
  - { t: "5:00", title: "Prediction, feedback queues and fair share" }
  - { t: "7:20", title: "What engines ship today" }
  - { t: "8:20", title: "Recap" }
recap:
  - "For a single server, serving the job with the shortest remaining processing time (SRPT) minimises mean response time."
  - "LLM serving breaks SRPT's assumptions: output length is unknown until the stop token, many jobs run at once, and the service rate depends on the batch."
  - "Length prediction (or ranking) approximates shortest-job-first, multi-level feedback queues approximate SRPT without predictions, and the Virtual Token Counter gives tenants bounded fairness while staying work conserving."
  - "vLLM ships FCFS and priority, SGLang adds cache-aware orders, and neither ships length prediction or fairness by default, so the gateway still carries much of the fairness burden."
---

[Lesson 19.6](../l06-preemption-recompute-swap/) decided who leaves when memory runs out. A related decision happens at every step even when memory is plentiful: requests compete for the token budget, and the scheduler must decide whose prefill runs first. This lesson surveys the policies, explains the classical result that tells us what an ideal policy would do, and shows why LLM serving makes that ideal hard to reach.

## Order matters: a two-request example

Two requests arrive at the same moment on an otherwise idle server. Request A needs 2 s of service and request B needs 20 s, and the server runs one at a time.

| Order | A finishes at | B finishes at | Mean response time |
|---|---|---|---|
| B then A (B arrived a microsecond earlier, FCFS) | 22 s | 20 s | 21 s |
| A then B (shortest job first) | 2 s | 22 s | 12 s |

Running the short job first cuts the mean almost in half, and B barely notices: it finishes at 22 s instead of 20 s. This is **head-of-line blocking** in reverse: under FCFS, one long request at the front delays everyone behind it.

## Seven policies and what each needs

| Policy | Needs | Good at | Fails when |
|---|---|---|---|
| FCFS | nothing | no starvation, simple | one long request blocks short ones (head-of-line blocking) |
| Static priority | a class per request | protecting interactive traffic | low classes starve under sustained load |
| Shortest job first (approximated) | a predicted output length or rank | mean latency | predictions are wrong; long jobs starve |
| Multi-level feedback (FastServe) | nothing; demote after each quantum | approximating SRPT without predictions | preemption overhead, KV pressure from many paused jobs |
| Fair share (VTC) | a tenant per request | isolation between tenants, work conserving | tenants differ in SLO rather than share |
| Cache-aware (LPM) | the prefix cache | throughput on shared prefixes | starvation of unique prompts; cost of matching |
| Deadline or slack | an SLO per request | goodput under mixed SLOs | infeasible deadlines cause thrashing without admission control |

Read the "Needs" column first. Every policy except FCFS needs information the engine does not naturally have: a class, a length, a tenant, a deadline. Much of the research in this area is about getting that information cheaply or doing without it.

## SRPT, and why LLMs break it

Queueing theory has a clean answer for one server. **SRPT** (shortest remaining processing time first, preempting whenever a shorter job arrives) minimises mean response time over all policies. Our two-request example is the simplest case of it.

LLM serving breaks all three of SRPT's assumptions:

1. **The job size is unknown.** The output length is decided by the model, one token at a time, and is known only when the stop token appears.
2. **Many jobs run at once.** The server is not one worker serving one job; a step serves dozens of requests together.
3. **The service rate depends on the batch.** As [Lesson 19.3](../l03-chunked-prefill/) showed, adding a request to a memory-bound step is almost free, so "running one job delays another" is not a fixed trade.

<div class="keyidea">The ideal policy, shortest remaining work first, needs the one thing an LLM server never knows in advance: how long each answer will be. Every practical policy either predicts that length, learns it while the request runs, or gives up on it and optimises something else, such as fairness.</div>

## Three responses: predict, feed back, share fairly

**Prediction.** Estimate each request's output length from its prompt, and serve short ones first. Learning to rank (Fu et al., NeurIPS 2024) argues that predicting an exact length is hard but a **ranking** is easier to learn, and a good ranking is enough to approximate shortest-job-first. The weak point is distribution shift: a predictor trained on one traffic mix can be wrong on another, and robustness to that is largely untested.

**Preemptive feedback queues.** FastServe (Wu et al., 2023) needs no prediction. Every job starts at the highest priority. Each time it uses up a quantum of service, it is demoted one level. Short jobs finish while still at high priority; long jobs sink. This approximates SRPT with no knowledge of lengths. The price is preemption: many paused jobs hold KV memory or must be recomputed ([Lesson 19.6](../l06-preemption-recompute-swap/)).

**Fairness.** When several **tenants** (customers, teams, API keys) share a server, the question changes from "minimise the mean" to "share fairly". The **Virtual Token Counter** (VTC; Sheng et al., OSDI 2024) keeps a counter per tenant of the weighted input and output tokens it has received, and admits next from the tenant with the smallest counter. When a tenant becomes active again after being idle, its counter is lifted to the level of the others so that it cannot bank unlimited credit. The paper proves a bound on the difference in service between backlogged tenants.

VTC is also **work conserving**: if only one tenant has work, that tenant gets the whole GPU. Compare per-tenant rate limits at a gateway ([Week 8](../../w08/)), which refuse a tenant's requests when it exceeds its quota even if the GPU is idle.

## What engines ship today

vLLM implements FCFS and priority. In the scheduler configuration the field `policy` selects them, and for priority "lower value means earlier handling", with ties broken by arrival time. A request's priority comes from the API request itself. SGLang adds cache-aware ordering on top of FCFS ([Lesson 19.5](../l05-sglang-scheduler/)).

Neither engine ships length prediction or fairness by default. That is why the gateway of [Week 8](../../w08/) still carries much of the fairness burden with quotas and rate limits, and why deadline-aware scheduling for mixed SLO classes is the subject of open problem w19-1 on the [week page](../#open-problems).

To compare policies we need a metric that rewards serving users within their latency targets, not raw tokens per second. The next lesson defines goodput and introduces the queueing formulas that explain why latency explodes near full load.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2401.00588">Fairness in Serving Large Language Models</a> (Sheng et al., OSDI 2024): token-cost fairness and the Virtual Token Counter with its bound.</li>
<li><span class="tag">Paper</span><b>Fast Distributed Inference Serving for Large Language Models (FastServe)</b> (Wu et al., arXiv 2023): skip-join multi-level feedback queues to approximate SRPT without length predictions.</li>
<li><span class="tag">Paper</span><b>Efficient LLM Scheduling by Learning to Rank</b> (Fu et al., NeurIPS 2024): ranking prompts by predicted output length to approximate shortest-job-first.</li>
<li><span class="tag">Book</span><b>Performance Modeling and Design of Computer Systems: Queueing Theory in Action</b> (Harchol-Balter, Cambridge University Press 2013): M/G/1, SRPT and scheduling for mean and tail response time.</li>
</ul>
