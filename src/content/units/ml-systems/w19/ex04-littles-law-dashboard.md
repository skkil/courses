---
course: "ml-systems"
week: 19
kind: "exercise"
order: 4
title: "Diagnose a dashboard with Little's law"
minutes: 8
summary: "A dashboard shows 6 requests/s, 9 s mean latency and 31 running requests: is the system healthy, and what would you look at next?"
covers:
  - "Applying Little's law to find hidden queues"
  - "Locating where waiting time accumulates"
  - "Choosing the next metrics to tell a KV-bound server from a compute-bound one"
chapters:
  - { t: "0:00", title: "The dashboard and the question" }
  - { t: "1:00", title: "What Little's law says must be true" }
  - { t: "2:40", title: "Where are the missing 23 requests" }
  - { t: "4:30", title: "What to look at next, and what each answer means" }
  - { t: "6:50", title: "Check and takeaway" }
---

## The problem

A dashboard for one LLM serving deployment shows, averaged over the last ten minutes:

| Metric | Value |
|---|---|
| Arrival rate at the gateway | 6 requests/s |
| Mean end-to-end latency (gateway to last token) | 9 s |
| Requests running in the engine (mean) | 31 |

This practises Little's law from [Lesson 19.8](../l08-goodput-and-queueing/) and the ceilings of [Lesson 19.9](../l09-three-ceilings/). Produce:

1. a yes-or-no judgement on whether the numbers are consistent and the system healthy, with the arithmetic;
2. an estimate of how much of the 9 s is spent waiting;
3. a list of the metrics you would look at next and what each possible reading would tell you.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Little's law, L = λ × W, holds for any stable system. Compute how many requests must be in the system according to the gateway's numbers.</p></details>
<details class="qz"><summary>Hint 2</summary><p>Compare that with the 31 the engine reports as running. The difference must be somewhere: which queues exist between a client and the GPU?</p></details>
<details class="qz"><summary>Hint 3</summary><p>Apply Little's law to the waiting requests alone: waiting time = number waiting / arrival rate. Then ask whether queueing shows up in TTFT or in TPOT.</p></details>

## Worked solution

1. **What Little's law requires.** L = λ × W = 6 requests/s × 9 s = **54 requests** in the system on average.

2. **The gap.** The engine reports 31 running, so about 54 − 31 = **23 requests** are somewhere else: in the engine's waiting queue, in the gateway's queue, or being retried by clients.

3. **How long they wait.** Little's law applies to the waiting part on its own: W_wait = 23 / 6 ≈ **3.8 s**. So roughly 4 s of the 9 s, about 43 percent of the latency, is queueing rather than service. Either the dashboard's latency includes queueing that the running count excludes (consistent, but then this is the queue), or there is a hidden queue nobody is watching.

4. **Is it healthy?** **No, or at least not comfortably.** The numbers are consistent with Little's law only if 23 requests are queued, and a system that spends about 40 percent of its latency waiting is near its knee ([Lesson 19.8](../l08-goodput-and-queueing/)): a small increase in load will grow the queue sharply.

5. **What to look at next, and what each reading means.**
   1. **The engine's waiting-queue length** (for vLLM, `num_requests_waiting`). If it holds about 23, the queue is in the engine; if it is near zero, look at the gateway's queue and the clients' retry counts.
   2. **TTFT percentiles.** Queueing shows up in TTFT, not in TPOT. A p99 TTFT of several seconds with a normal TPOT confirms that waiting, not slow decoding, is the problem.
   3. **KV-cache usage and the preemption counter.** KV usage near 100 percent with few preemptions means admission is **KV bound**: the engine cannot admit more because their prompts do not fit (the long-context case of Lesson 19.9). More replicas or shorter contexts help more than a faster kernel.
   4. **GPU busy time spent on prefill.** If KV usage is low but the GPU is busy with prefill, the **prefill-compute ceiling** binds instead; a smaller model, faster prefill or more GPUs are the levers.
   5. **Preemptions high and KV near full.** Admission is over-optimistic and the engine is thrashing; tighten admission or reduce `max_num_seqs` ([Lesson 19.6](../l06-preemption-recompute-swap/)).

**Sanity check.** Check the arithmetic the other way: if the 31 running requests are all of the service, service time is 31 / 6 ≈ 5.2 s, and 5.2 s + 3.8 s = 9 s, matching the dashboard. A 5 s service time for chat-sized answers (a few hundred tokens at 15 to 25 ms each) is plausible, so the split is believable.

## Takeaway

Little's law turns any two of rate, latency and occupancy into the third. When a dashboard's numbers do not add up, the difference is a queue, and finding which queue it is (engine, gateway or clients) is the first step of every latency investigation.
