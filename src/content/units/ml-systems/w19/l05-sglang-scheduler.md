---
course: "ml-systems"
week: 19
kind: "lesson"
order: 5
title: "The SGLang scheduler and its admission bet"
minutes: 8
summary: "How does SGLang schedule a step, why does it admit requests optimistically, and how does it compare with vLLM V1?"
covers:
  - "SGLang's event loops and the overlap of CPU scheduling with GPU work"
  - "PrefillAdder and the new-token ratio as an optimistic admission rule"
  - "Cache-aware queue orders: LPM and DFS-weight"
  - "A side-by-side comparison of SGLang and vLLM V1 scheduling"
chapters:
  - { t: "0:00", title: "Same job, different bet" }
  - { t: "0:50", title: "The event loop and zero-overhead overlap" }
  - { t: "2:40", title: "PrefillAdder and the new-token ratio" }
  - { t: "4:50", title: "Cache-aware queue orders" }
  - { t: "6:10", title: "SGLang and vLLM side by side" }
  - { t: "7:20", title: "Recap" }
recap:
  - "SGLang's overlap event loop processes step n's results on the CPU while the GPU runs step n+1, the same idea as vLLM's async scheduling."
  - "PrefillAdder admits waiting requests while tracking remaining total tokens, remaining input tokens and the chunk budget."
  - "SGLang reserves only a fraction of each request's maximum output (the new-token ratio), lowers that fraction while things go well, and raises it after a retraction."
  - "Cache-aware orders such as longest prefix match raise prefix-cache hits but can starve unique prompts, and SGLang falls back to FCFS when the queue is long."
---

[Lesson 19.4](../l04-vllm-v1-scheduler/) followed one step through vLLM V1, which admits a request only when its whole input fits in memory. SGLang, the other widely used open engine, makes the same per-step decisions with a different structure and a different bet: it admits work **optimistically** and backs off when it was wrong. Seeing both designs makes it clear which parts of a scheduler are forced by the problem and which are choices.

## The event loop and zero-overhead overlap

SGLang's scheduler is a single class in `python/sglang/srt/managers/scheduler.py`. Policy code lives in `schedule_policy.py` (`SchedulePolicy`, `PrefillAdder`, `AddReqResult`), and batch structures in `schedule_batch.py` (`Req` for one request, `ScheduleBatch` for one step).

The plain main loop, `event_loop_normal`, does four things in order:

1. receive new requests from the tokenizer process;
2. call `get_next_batch_to_run` to decide the next step;
3. call `run_batch` to execute it on the GPU;
4. call `process_batch_result` to append tokens, check stops and free memory.

In this loop the GPU sits idle during steps 1, 2 and 4. With fast GPUs and small models, those CPU phases can take a sizeable fraction of a step. The default loop, `event_loop_overlap`, therefore keeps a result queue: while the GPU runs step n+1, the CPU processes the results of step n. This is the "zero-overhead" scheduler SGLang introduced in late 2024, and vLLM's `async_scheduling` is the same idea.

A comment in the code notes one exception: overlap is disabled for two consecutive prefill batches, to improve the first one's TTFT. Overlap delays when a step's results are processed by one step, and for a request waiting on its first token, that delay is pure TTFT.

## PrefillAdder and the new-token ratio

When the scheduler builds a step with new prompts, `PrefillAdder` decides which waiting requests to admit. It tracks three quantities as it adds requests:

- **remaining total tokens**: free KV memory, minus what admitted requests are expected to need;
- **remaining input tokens**: how many prompt tokens this step may still take;
- **remaining chunk budget**: the chunked-prefill budget for this step.

The interesting part is "expected to need". A decoding request's KV cache grows by one token per step until it stops, and its maximum is the request's `max_new_tokens`. Reserving that maximum for every request would be safe but wasteful: most answers stop long before their limit. So SGLang reserves only a fraction of each request's maximum output, the **new-token ratio**.

Here is an illustrative example (the numbers are ours, not SGLang defaults). Ten running requests each have `max_new_tokens = 1,000`. With a ratio of 1.0 the scheduler reserves 10,000 tokens of future growth; with a ratio of 0.3 it reserves 3,000, leaving 7,000 tokens of memory to admit more requests now.

The ratio adapts:

- while things go well, the scheduler **decays** the ratio, admitting more aggressively;
- when decode runs out of KV memory, it **retracts** running requests (SGLang's word for preempting them back to the waiting queue; `retract_all` and `retraction_discard` appear in the imports) and **raises** the ratio, admitting more cautiously.

<div class="keyidea">Every admission is a bet on how long the answers will be. vLLM bets cautiously on the input (the whole prompt must fit) and preempts on overflow; SGLang bets optimistically on the output (a decaying fraction of the maximum) and retracts on overflow. Neither uses a calibrated distribution of remaining lengths.</div>

That last sentence is open problem w19-2 on the [week page](../#open-problems). The flag `--schedule-conservativeness` scales how cautious the bet is.

## Cache-aware queue orders

`SchedulePolicy` decides the order of the waiting queue. SGLang keeps its prefix cache in a **radix tree**: a tree of token sequences in which requests that share a prefix share a path, so their common prefix is stored and computed once. Two policies use that tree:

- **LPM (longest prefix match)**: serve first the waiting request whose prompt has the longest cached prefix. It maximises cache hits and so minimises prefill work.
- **DFS-weight**: order requests by walking the radix tree depth first, so that requests sharing a prefix run close together while that prefix is still cached.

The cache-agnostic options are **FCFS** (first come, first served), **LOF** (longest output first) and **random**.

Cache-aware order has two costs. A request with a unique prompt has no cached prefix and can be passed over again and again (starvation). And computing prefix matches for every waiting request at every step is itself expensive. SGLang therefore falls back from LPM to FCFS when the queue is long.

These knobs are exposed as server flags: `--schedule-policy`, `--chunked-prefill-size`, `--max-running-requests` and `--schedule-conservativeness`. Flags change between versions, so check `--help` for the version you install.

## SGLang and vLLM side by side

| | vLLM V1 | SGLang |
|---|---|---|
| Step budget | `max_num_batched_tokens`, `max_num_seqs` | `--chunked-prefill-size`, `--max-running-requests` |
| Queue order | FCFS or priority (`--scheduling-policy`) | lpm, dfs-weight, fcfs, lof, random |
| Admission | full input must fit (`scheduler_reserve_full_isl`), watermark | new-token ratio, conservativeness |
| Out of KV | preempt by recomputation | retract to waiting queue, raise new-token ratio |
| CPU-GPU overlap | async scheduling | overlap event loop |

The rows show what is forced and what is chosen. Both engines must cap a step's tokens and requests, order a queue, decide admission under uncertainty, recover from memory overflow and hide CPU time. They differ in how optimistic admission is and whether the queue order knows about the cache.

Both engines recover from overflow by throwing work away and redoing it later. The next lesson asks whether that is wise, by comparing recomputation with copying the KV cache to host memory.

## Go deeper

<ul class="reads">
<li><span class="tag">Code</span><a href="https://github.com/sgl-project/sglang">SGLang</a> (SGLang team): read python/sglang/srt/managers/scheduler.py and schedule_policy.py for the overlap loop, PrefillAdder and cache-aware policies.</li>
<li><span class="tag">Start here</span><a href="https://www.aleksagordic.com/blog/vllm">Inside vLLM: Anatomy of a High-Throughput LLM Inference System</a> (Aleksa Gordić, blog 2025): a guided tour of the V1 engine core, scheduler and KV manager; read it with the scheduler source open.</li>
</ul>
