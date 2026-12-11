---
course: "ml-systems"
week: 19
kind: "lesson"
order: 1
title: "Why the scheduler sets your tail latency"
minutes: 7
summary: "Why does one small component, the engine's scheduler, decide whether a GPU serves its users in 300 ms or in 30 s?"
covers:
  - "Why batching decode steps is almost free throughput"
  - "Why the KV cache caps the batch and forces choices"
  - "The three decisions a scheduler makes every step"
  - "The map of this week's lessons, labs and exercises"
chapters:
  - { t: "0:00", title: "Same GPU, same model: 300 ms or 30 s" }
  - { t: "1:10", title: "Decode is memory bound, so batching is free" }
  - { t: "3:00", title: "The KV cache caps the batch" }
  - { t: "4:20", title: "When, how much, whom: the scheduler's job" }
  - { t: "5:30", title: "The map of the week" }
  - { t: "6:30", title: "Recap" }
recap:
  - "A decode step streams all the weights once, so adding requests to the batch costs little extra time and multiplies throughput."
  - "Each running request holds KV-cache memory that grows by one token per step, so the batch cannot grow without limit."
  - "The scheduler decides every few milliseconds when to batch, how many tokens to put in a step, and whom to run first or push out."
  - "On the same GPU and model, a good and a bad scheduler can differ by a factor of 100 in p99 time to first token."
---

Imagine two servers with the same GPU and the same model. On one, a user waits 300 ms for the first word of an answer, even at the slowest 1 percent of requests. On the other, the same user sometimes waits 30 s. Nothing about the hardware or the kernels differs. What differs is a few hundred lines of code that run every few milliseconds: the engine's **scheduler**. This lesson explains why that component has so much power, and maps out how we will study it this week.

## Decode is memory bound, so batching is almost free

Recall the two phases of LLM inference from [Week 2](../../w02/). **Prefill** processes the whole prompt in one pass and produces the first token. **Decode** then produces one token per forward pass, for each request, until the answer ends. [Week 3](../../w03/) showed that decode is **memory bound**: its time is set by how fast the GPU can read the weights from memory, not by how fast it can multiply.

That fact has a striking consequence. In one decode step, the GPU reads every weight once and multiplies it by one token's activations. If we put 14 requests into the same step, the GPU still reads every weight once; it just multiplies each weight by 14 vectors instead of 1. The extra arithmetic hides under the memory traffic.

Here is a concrete number on the course's **entry tier** (an 8 GB consumer GPU with about 272 GB/s of memory bandwidth). Take an 8B model quantised to 4.9 bits per weight, so the weights are about 4.9 GB.

| Quantity | Computation | Result |
|---|---|---|
| Time to stream the weights once | 4.9 GB / 272 GB/s | about 18 ms |
| One step, 1 request | 18 ms plus about 2 ms overhead | about 20 ms, so 50 tokens/s |
| One step, 14 requests (weights only) | still about 18 ms plus 2 ms | about 20 ms, so about 700 tokens/s |

With 14 requests the step barely gets longer, yet the server produces 14 times as many tokens. (Each running request also reads its own KV cache, which adds a few milliseconds per step at this batch size; [Lesson 19.9](../l09-three-ceilings/) puts that term back.) This is why every serious engine batches decode steps: throughput per GPU, and therefore cost per token, depends on it.

## The KV cache caps the batch

If batching is almost free, why not batch every request at once? Because each request needs memory. [Week 5](../../w05/) introduced the **KV cache**: the attention keys and values of every token a request has seen, kept so that each new token does not recompute them. For an 8B model of the Llama 3 shape it costs 128 KiB per token.

On the entry tier, after 4.9 GB of weights and the runtime's own buffers, only about 2 GB is left for the KV cache, which is about 16,000 tokens. If requests average 1,000 prompt tokens, only about a dozen fit at once. And the cache of each decoding request grows by one token every step, so a batch that fits now may not fit 200 steps later.

<div class="keyidea">Batching makes each step serve more users for almost the same cost, but the KV cache limits how many users fit. The scheduler lives between these two facts and decides, every step, who runs.</div>

## When, how much and whom: the scheduler's three decisions

At every **iteration** (one forward pass of the engine, often called a step), the scheduler answers three questions.

1. **When to batch.** Does a newly arrived request join the running batch at the next step, or wait for the whole batch to finish? ([Lesson 19.2](../l02-continuous-batching/))
2. **How much to batch.** How many tokens go into one step? A long prompt processed in one step freezes every other user's stream; processed in small pieces, it delays its own first token. ([Lesson 19.3](../l03-chunked-prefill/))
3. **Whom first, and whom out.** When memory runs short, which request waits, and which running request is pushed out (**preempted**)? When many wait, in what order are they served? ([Lessons 19.6](../l06-preemption-recompute-swap/) and [19.7](../l07-scheduling-policies/))

The metrics that judge these decisions come from [Week 7](../../w07/): **TTFT** (time to first token, which includes any time spent queueing) and **TPOT** (time per output token, the average gap between streamed tokens after the first). The difference between 300 ms and 30 s at p99 TTFT is almost entirely queueing and stalls, which is exactly what the scheduler controls.

## The map of this week

We build the scheduler up from first principles, then read real code, then learn to predict capacity before measuring it.

<div class="flow"><div><b>Batching</b><small>static, dynamic, continuous (L2)</small></div><div><b>Step cost</b><small>step-time model, chunked prefill (L3)</small></div><div><b>Real engines</b><small>vLLM V1 (L4), SGLang (L5)</small></div><div><b>Memory pressure</b><small>preemption (L6), policies (L7)</small></div><div class="hot"><b>Capacity</b><small>goodput, queueing (L8), ceilings (L9)</small></div><div><b>Frontier</b><small>open questions (L10)</small></div></div>

After the lessons, five lab problems take you from calibration to a working scheduler simulator that runs on any laptop, and then to measurements of vLLM on an entry-tier GPU. Five exercises practise the key calculations: slot utilisation, token budgets, preemption costs, Little's law and critiquing a paper.

This week also opens Part IV of the course, the serving engine. Weeks 20 to 23 build on it: KV-cache memory management, decoding acceleration, long context and GPU sharing. The research question at the end of the week, scheduling when nobody knows how long an answer will be, is also the engine-level half of the course's research Direction B (see the [Research tab](../../research/)).

We start with the first decision: when should a new request join the batch? The next lesson shows how the answer changed from "when the batch ends" to "at the very next step".
