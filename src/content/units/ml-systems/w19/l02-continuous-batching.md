---
course: "ml-systems"
week: 19
kind: "lesson"
order: 2
title: "From static to continuous batching"
minutes: 8
summary: "How should an engine form its batches so that no slot sits idle while short answers wait for long ones?"
covers:
  - "Static, dynamic and continuous batching, and when each fits"
  - "Computing slot utilisation for a set of output lengths"
  - "Orca's iteration-level scheduling and selective batching"
  - "The token-budget data model of a modern scheduler"
chapters:
  - { t: "0:00", title: "Four answers, one batch, 65 percent waste" }
  - { t: "1:40", title: "Dynamic batching and why it suits single-pass models" }
  - { t: "3:00", title: "Continuous batching: re-form the batch every step" }
  - { t: "4:30", title: "Selective batching: the trick that made it work" }
  - { t: "6:10", title: "The data model: a step is a token budget" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Static batching holds every slot until the longest answer in the batch ends, so its utilisation is the mean length divided by the maximum length."
  - "Dynamic batching groups requests by a time limit or a size limit; it is enough for single-pass models but inherits static batching's waste for LLMs."
  - "Continuous (iteration-level) batching re-forms the batch at every forward pass: finished requests leave at once and waiting requests join at the next step."
  - "Selective batching runs the token-wise GEMMs on all tokens concatenated and handles attention per request, which is what lets requests of different lengths share one step."
  - "A modern scheduler step is a set of (request, new tokens) pairs under a token budget and a cap on the number of requests."
---

[Lesson 19.1](../l01-why-scheduling-matters/) showed that batching decode steps is almost free throughput. But a batch is a group of requests whose answers have different lengths, and nobody knows those lengths in advance. This lesson answers the first scheduling question: when does a request join a batch and when does it leave? The answer has changed three times, and each change removed a kind of waste.

## Static batching: everyone waits for the longest answer

**Static batching** collects B requests, runs them together, and returns the batch when every request has finished. It is the simplest design and the one you get by calling a model's `generate` function on a padded batch.

Its problem is that the batch finishes only when its **longest** answer finishes. Take four requests whose answers are 10, 50, 100 and 400 tokens long.

1. The batch runs for 400 steps, because the longest answer needs 400 tokens.
2. It holds four slots for those 400 steps: 4 × 400 = 1,600 slot-steps.
3. Useful work is 10 + 50 + 100 + 400 = 560 slot-steps.
4. Utilisation is 560 / 1,600 = **35 percent**. Nearly two thirds of the GPU's batch capacity does nothing.

The latency is just as bad. The 10-token request is done after 10 steps, but its user waits another 390 steps for the batch to end. In general, static utilisation equals the mean output length divided by the maximum; [Exercise 19.1](../ex01-static-batching-utilisation/) works out the expected value when lengths are random.

## Dynamic batching: good for single-pass models

**Dynamic batching** is what general inference servers such as NVIDIA Triton Inference Server offer. The server waits until it has a maximum batch size or a time limit has passed (say 5 ms), whichever comes first, and then runs one forward pass on whatever it has collected.

For models that answer in **one forward pass** this is exactly right. Vision classifiers, embedding models and rerankers ([Week 6](../../w06/)) all work this way: every request in the batch costs the same single pass, so nobody waits for anybody. A few milliseconds of collection buys a much larger batch.

For an LLM, which runs hundreds of forward passes per request, dynamic batching only changes how the batch **starts**. Once formed, the batch still runs until its longest answer ends, so it inherits all of static batching's waste.

## Continuous batching: re-form the batch every step

**Continuous batching** removes the waste by changing the unit of scheduling. Instead of scheduling whole requests, the engine schedules **iterations**: one forward pass that produces one new token for each running request. After every iteration, the scheduler looks again.

- A request that just produced its stop token leaves the batch immediately, and its memory is freed.
- A request that arrived during the last step joins at the next one.
- Nobody waits for a stranger's long answer.

With our four requests, the slot of the 10-token request is free after step 10 and a waiting request can use it at step 11. Whenever work is waiting, every slot is busy.

The Orca paper (Yu et al., OSDI 2022) named this **iteration-level scheduling**. It also solved the obstacle that had kept engines from doing it: requests in one step are at different positions with different context lengths, so their tensors have different shapes.

### Selective batching

Orca's answer is **selective batching**. Look at which operators actually care which request a token belongs to.

| Operator | Needs per-request context? | How it runs in a mixed step |
|---|---|---|
| QKV projection, output projection, MLP (the GEMMs) | No: each token is multiplied by the same weights | All tokens of all requests concatenated into one matrix, one GEMM |
| Attention | Yes: each token attends to its own request's past | Per request, over that request's keys and values |

Because almost all FLOPs and all weight reads are in the GEMMs, flattening the tokens into one matrix captures nearly the whole benefit of batching. Only attention is split by request. Later engines went further: with paged KV memory ([Week 20](../../w20/)) and attention kernels that handle ragged batches ([Week 17](../../w17/)), attention also runs as one batched kernel.

Every serious engine today uses this design: vLLM, SGLang, TensorRT-LLM (which calls it in-flight batching) and llama.cpp's server, whose fixed set of **slots** are filled and emptied step by step.

<div class="keyidea">Schedule iterations, not requests. If the batch is re-formed after every forward pass, finished requests leave at once and waiting requests join at once, so no slot idles while work waits.</div>

## The data model: a step is a token budget

Once tokens are flattened, a step no longer has "a batch of requests" with one shape. It has a flat list of tokens. A decoding request contributes 1 token. A request whose prompt is being processed contributes some number of prompt tokens, possibly only part of its prompt (a **chunk**, the subject of the next lesson).

<div class="formula">One step processes a flat list of tokens: Σ_decoding 1 + Σ_prefilling chunk_i ≤ token budget, and Σ requests ≤ max sequences</div>

That one line is the whole data model of a modern scheduler. A step is a set of (request, number of new tokens) pairs, subject to two limits:

- a **token budget**: the most tokens one forward pass may process (vLLM calls it `max_num_batched_tokens`);
- a **request cap**: the most requests that may be active at once (vLLM's `max_num_seqs`).

The scheduler's job, every few milliseconds, is to choose that set. Everything else this week is about how to choose it well: how big the budget should be, who gets into the set first, and what to do when the KV cache cannot hold everyone.

The next lesson asks how big a step should be. Mixing a long prompt into a step with many decoding requests turns out to have a price, and a simple model of step time tells us exactly what it is.

## Go deeper

<ul class="reads">
<li><span class="tag">Classic paper</span><a href="https://www.usenix.org/conference/osdi22/presentation/yu">Orca: A Distributed Serving System for Transformer-Based Generative Models</a> (Yu et al., OSDI 2022): iteration-level scheduling and selective batching.</li>
<li><span class="tag">Blog</span><a href="https://www.databricks.com/blog/llm-inference-performance-engineering-best-practices">LLM Inference Performance Engineering: Best Practices</a> (Databricks, 2023): latency metrics and batching trade-offs from an operator's perspective.</li>
</ul>
