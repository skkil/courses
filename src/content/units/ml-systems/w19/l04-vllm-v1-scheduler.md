---
course: "ml-systems"
week: 19
kind: "lesson"
order: 4
title: "One engine step inside vLLM V1"
minutes: 9
summary: "What exactly happens, module by module, when vLLM V1 schedules and runs one step?"
covers:
  - "The engine-core loop: schedule, execute, update"
  - "How Scheduler.schedule() fills the token budget, running requests first"
  - "Which request vLLM preempts under FCFS and under priority"
  - "Admission and overlap settings: full-input reservation, watermark, async scheduling"
chapters:
  - { t: "0:00", title: "Why read the scheduler's source" }
  - { t: "0:50", title: "Processes and modules of the V1 engine" }
  - { t: "2:30", title: "One step, end to end" }
  - { t: "3:50", title: "Inside Scheduler.schedule(), line by line" }
  - { t: "6:20", title: "Admission and overlap settings" }
  - { t: "8:10", title: "Recap" }
recap:
  - "vLLM V1 runs an engine-core busy loop of schedule, execute and update, in a process separate from the API server."
  - "Scheduler.schedule() serves running requests first, then admits waiting requests only if nobody was preempted in this step."
  - "When KV blocks run out, the victim under FCFS is the most recently admitted running request; under priority it is the running request with the largest (priority, arrival time) pair."
  - "vLLM has no separate prefill and decode phases in its data model: a request has computed tokens and tokens still to compute, which lets chunked prefill, prefix caching and speculative decoding compose."
  - "Admission settings such as full-input reservation and the watermark exist to prevent over-admission and preemption thrashing."
---

[Lesson 19.3](../l03-chunked-prefill/) gave us a model of what a step costs and a rule for its token budget. A model is only useful if we know how a real engine applies it, so this lesson follows one step through vLLM V1, the current engine architecture of vLLM. Reading the scheduler's source is the fastest way to learn the real policy: documentation describes intentions, code decides who waits.

## Processes and modules of the V1 engine

vLLM V1 splits the engine into processes ([Week 7](../../w07/) introduced the reason). An **API server** process handles HTTP, tokenisation and streaming. A separate **engine core** process runs a busy loop with three phases: schedule, execute, update. The split keeps Python work on the HTTP side from stealing time from the loop that keeps the GPU busy.

The scheduling code lives in a handful of modules (names checked against the main branch's imports for this course):

| Module | What it holds |
|---|---|
| `vllm/v1/core/sched/scheduler.py` | the `Scheduler` class and its `schedule()` and `update_from_output()` methods |
| `vllm/v1/core/sched/output.py` | the typed result of a step: `SchedulerOutput`, `NewRequestData`, `CachedRequestData` |
| `vllm/v1/core/sched/request_queue.py` | `create_request_queue`, which builds the waiting queue for the configured `SchedulingPolicy` |
| `vllm/v1/core/kv_cache_manager.py` | `KVCacheManager`, which hands out KV blocks |
| `vllm/v1/request.py` | the `Request` object that tracks one request's state |

## One step, end to end

Here is the life of one engine-core iteration. The highlighted box is the scheduler's decision, which everything else carries out.

<div class="flow"><div><b>Running first</b><small>each running request gets its new tokens (1 for decode, a chunk for an unfinished prefill)</small></div><div><b>allocate_slots</b><small>KV blocks for those tokens; on failure, preempt a victim</small></div><div><b>Waiting next</b><small>only if nobody was preempted this step; prefix-cache lookup first</small></div><div class="hot"><b>SchedulerOutput</b><small>new, resumed and running requests, tokens per request, block IDs</small></div><div><b>Model runner</b><small>build flat inputs, run the forward, sample</small></div><div><b>update_from_output</b><small>append tokens, check stop, free finished requests</small></div></div>

The model runner receives a `SchedulerOutput` that says, for each scheduled request, how many new tokens to process and which KV blocks hold its cache. It flattens all those tokens into one input (the selective batching of [Lesson 19.2](../l02-continuous-batching/)), runs the forward pass and samples. Then `update_from_output` appends the new tokens to each request, checks stop conditions and frees the blocks of finished requests.

## Inside Scheduler.schedule(), line by line

Reading `Scheduler.schedule()` carefully gives the real policy. In numbered steps:

1. **Start the budget.** `token_budget = self.max_num_scheduled_tokens`, which comes from `max_num_batched_tokens`.
2. **Loop over running requests first.** For each, compute the tokens still to process: prompt and output tokens (including speculative ones) minus `num_computed_tokens`. A decoding request needs 1; a request in the middle of a chunked prefill needs the rest of its prompt.
3. **Cap that number** by the remaining budget and by `long_prefill_token_threshold`, so one long prompt cannot take the whole step.
4. **Ask for KV blocks.** The scheduler calls the KV cache manager's `allocate_slots` for those tokens.
5. **If allocation fails, preempt.** The scheduler picks a victim among running requests, frees its blocks and retries:
   - under the **priority** policy, the victim is `max(self.running, key=lambda r: (r.priority, r.arrival_time))`. Lower values mean higher priority, so this is the lowest-priority request and, among equals, the latest arrival;
   - under **FCFS**, the victim is `self.running.pop()`, the most recently admitted request.
6. **Admit waiting requests, but only if nobody was preempted in this step.** If memory was short enough to evict someone, admitting new work would just cause more evictions.
7. **For each waiting request, look up the prefix cache first**, so tokens already cached are not recomputed, then schedule its uncached tokens within the remaining budget.
8. **Stop** when the budget is spent, the waiting queue is empty, or the cap on active requests (`max_num_seqs`) is reached.

Two design choices stand out. Serving running requests first is the decode-first policy of [Lesson 19.3](../l03-chunked-prefill/): streams already in progress keep flowing, and new prompts take what is left. Preempting the newest request under FCFS throws away the least work and respects arrival order.

<div class="keyidea">vLLM does not distinguish prefill and decode phases in its data model at all. A request simply has computed tokens and tokens still to compute, and every step gives some requests some tokens. That single abstraction is what lets chunked prefill, prefix caching and speculative decoding compose.</div>

Consider what this means for prefix caching. A new request whose first 900 prompt tokens are already cached simply starts with `num_computed_tokens = 900`. No special path is needed. A speculative decoding step is a request with several tokens to compute instead of one. A chunked prefill is a request that gets fewer tokens than it needs this step.

## Admission and overlap settings

Several newer fields in the same configuration shape admission and overhead. Check their defaults with `vllm serve --help` for the version you install.

- `scheduler_reserve_full_isl` (default true): admit a request only if its **whole input** fits in the KV cache, not just its first chunk. Without this, the engine can admit many requests on their first chunks, discover a few steps later that their prompts do not fit, and thrash.
- `watermark`: keep a fraction of KV blocks free when admitting, as headroom for running requests whose caches grow by one token per step.
- `async_scheduling`: let the scheduler prepare step n+1 while the GPU executes step n. A Python scheduler takes time; if the GPU waits for it between steps, those gaps add directly to TPOT.
- `stream_interval`: send several tokens per streamed message, which cuts host-side overhead when thousands of streams are open.

The first two are admission control, the subject of open problem w19-2 on the [week page](../#open-problems): how much future KV growth to reserve. The last two are about keeping the GPU busy, which matters more as GPUs get faster and the fixed overhead c of [Lesson 19.3](../l03-chunked-prefill/) becomes a larger share of each step.

SGLang makes the same decisions with a different structure and a bolder admission bet. The next lesson reads its scheduler and compares the two engines side by side.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://www.aleksagordic.com/blog/vllm">Inside vLLM: Anatomy of a High-Throughput LLM Inference System</a> (Aleksa Gordić, blog 2025): a guided tour of the V1 engine core, scheduler and KV manager; read it with the scheduler source open.</li>
<li><span class="tag">Code</span><a href="https://github.com/vllm-project/vllm/blob/main/vllm/v1/core/sched/scheduler.py">vLLM V1 Scheduler.schedule()</a> (vLLM): the running-then-waiting loop, token budget and preemption victim choice discussed above.</li>
<li><span class="tag">Code</span><a href="https://github.com/vllm-project/vllm/blob/main/vllm/config/scheduler.py">vLLM SchedulerConfig</a> (vLLM): every scheduling knob with its default and docstring.</li>
</ul>
