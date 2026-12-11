---
course: "ml-systems"
week: 19
kind: "lesson"
order: 8
title: "Goodput, Little's law and the knee"
minutes: 9
summary: "How should we measure a serving engine so that the number maps to cost, and why does latency explode long before the GPU is fully busy?"
covers:
  - "SLOs, SLO attainment and the two meanings of goodput"
  - "Little's law as a sanity check on any dashboard"
  - "M/M/1 and M/G/1 intuition for the latency knee"
  - "The backend analogy: the scheduler as a connection pool with a memory quota"
chapters:
  - { t: "0:00", title: "Higher throughput, unhappier users" }
  - { t: "1:20", title: "SLO attainment and goodput" }
  - { t: "3:00", title: "Little's law on a dashboard" }
  - { t: "4:30", title: "The knee: waiting time near full load" }
  - { t: "6:40", title: "Engineer's view: a connection pool with a memory quota" }
  - { t: "8:10", title: "Recap" }
recap:
  - "SLO attainment is the fraction of requests that meet both their TTFT and TPOT targets."
  - "In DistServe's definition, goodput is the highest request rate per GPU at which a target attainment such as 90 percent is met; always state which definition you use."
  - "Little's law, L = λ × W, holds for any stable system and is the first sanity check on a serving dashboard."
  - "Time in system grows like 1/(1 − ρ): twice the service time at 50 percent utilisation, ten times at 90 percent, so latency-bound services must run below the knee."
  - "Highly variable service times (large C_s) make waiting worse at the same utilisation, and LLM output lengths are highly variable."
---

[Lesson 19.7](../l07-scheduling-policies/) compared policies in words. To compare them in numbers we need the right metric, and the obvious one is wrong. This lesson defines **goodput**, the metric that maps to cost, and gives three formulas from queueing theory that every scheduler designer uses: Little's law, and the M/M/1 and M/G/1 waiting times that explain the **knee** of the latency curve you first measured in [Week 10](../../w10/).

## SLO attainment and goodput

Throughput in tokens per second rewards large batches. Push more requests into the engine and tokens per second keeps rising, even while most users wait seconds for their first token. A metric that improves as users get angrier is not the one to optimise.

Instead, define a **service-level objective (SLO)** on the two latencies a user feels:

- **TTFT** (time to first token, including queueing), for example at most 2 s;
- **TPOT** (time per output token after the first, the average gap between streamed tokens), for example at most 100 ms.

**SLO attainment** is the fraction of requests that meet both targets. DistServe (Zhong et al., OSDI 2024) defines **goodput** as the maximum request rate per GPU at which a target attainment, for example 90 percent, is met.

Some papers instead call "requests per second that met the SLO" goodput. The two are different numbers: the first is a capacity, the second a measured rate at one load. Always state which definition you use. This course uses DistServe's.

Goodput is the number that maps to cost. If one GPU sustains 0.6 requests/s at 90 percent attainment, then a fleet that must serve 60 requests/s needs about 100 GPUs, and each GPU-hour serves about 0.6 × 3,600 = 2,160 requests within target.

## Little's law on a dashboard

<div class="formula">Little's law: L = λ × W &nbsp;&nbsp; (requests in system = arrival rate × time in system)</div>

Little's law holds for any **stable** system (one where requests do not pile up forever), whatever the arrival pattern, the length distribution or the scheduling policy. That generality makes it the first sanity check on a dashboard.

Example: the gateway reports 2 requests/s arriving and a mean end-to-end latency of 6 s. Then the system must hold L = 2 × 6 = 12 requests on average, counting both running and waiting ones. If the engine shows only 5 running, the other 7 are waiting somewhere, and you should find out where. [Exercise 19.4](../ex04-littles-law-dashboard/) works through exactly this diagnosis.

## The knee: waiting time near full load

To see why latency explodes, use the simplest queue: one server, random (Poisson) arrivals, mean service time S, and **utilisation** ρ (the fraction of time the server is busy, equal to arrival rate × S).

<div class="formula">M/M/1: W = S / (1 − ρ) &nbsp;&nbsp; M/G/1 wait: W_q = S × ρ/(1 − ρ) × (1 + C_s²)/2</div>

M/M/1 assumes exponential service times; M/G/1 allows any service-time distribution, summarised by its **coefficient of variation** C_s (standard deviation divided by mean). W is time in system, W_q time spent waiting before service starts.

Plug in a few utilisations for M/M/1:

| Utilisation ρ | 0.5 | 0.8 | 0.9 | 0.95 |
|---|---|---|---|---|
| Time in system W | 2S | 5S | 10S | 20S |

Going from 50 to 90 percent busy multiplies the time in system by five; the last 5 percent doubles it again. This is the **knee**, and it is why "run the GPU at 100 percent" is wrong for a latency-bound service.

Variability makes it worse. At ρ = 0.8, the factor ρ/(1 − ρ) is 4. With constant service times (C_s = 0), W_q = 4S × 0.5 = 2S. With C_s = 1.5, W_q = 4S × (1 + 2.25)/2 = 6.5S, more than three times as long. LLM output lengths are highly variable (C_s is often above 1), so an LLM server waits more at the same utilisation than a server with uniform jobs.

A batching server is not M/G/1: its service rate grows with batch size until the KV cache runs out. So treat these formulas as intuition and use simulation for numbers. But the shape holds: latency explodes as you approach the capacity limit, and that limit is set by whatever resource saturates first.

<div class="keyidea">Measure capacity as goodput, the highest load at which most users still meet their latency targets, not as peak tokens per second. Because waiting time grows like 1/(1 − ρ), goodput always sits well below the raw capacity limit.</div>

## Engineer's view

The scheduler is less exotic than it looks. If you have operated a backend service, you already know its parts.

<div class="lens"><h4>The scheduler is a connection pool with a memory quota</h4><p style="margin:0">Everything in this lecture has a backend analogue you already know. Admission is the maximum size of a connection pool; the KV reservation is a memory quota; preemption is the operating system reclaiming pages; priorities and VTC are weighted fair queuing in a multi-tenant queue. The lessons transfer too. Watch the distribution (p99 TTFT, maximum inter-token gap), not the mean. Run below the knee. When overloaded, reject early with a 503 (vLLM's <code>max_num_queued_reqs</code> does exactly this) rather than accept and fail late. And never let a gateway push requests into an engine blind: route and admit on the engine's own signals (waiting queue length, KV usage, preemption count from <a href="../../w10/">Week 10</a>'s metrics), or the engine will thrash inside where you cannot see it.</p></div>

The formulas in this lesson tell us the shape of the curve. The next lesson uses Little's law and the step-time model together to locate where the curve bends for a real workload, before running a single experiment.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2401.09670">DistServe: Disaggregating Prefill and Decoding for Goodput-optimized LLM Serving</a> (Zhong et al., OSDI 2024): the goodput and SLO-attainment definitions.</li>
<li><span class="tag">Classic paper</span><b>A Proof for the Queuing Formula L = λW</b> (Little, Operations Research 1961): the law used on every dashboard in this course.</li>
<li><span class="tag">Book</span><b>Performance Modeling and Design of Computer Systems: Queueing Theory in Action</b> (Harchol-Balter, Cambridge University Press 2013): M/G/1, SRPT and scheduling for mean and tail response time.</li>
</ul>
