---
course: "ml-systems"
week: 22
kind: "lesson"
order: 12
title: "Serving long requests next to short ones"
minutes: 8
summary: "What changes in scheduling, admission, pricing, caching and capacity planning when a few long-context requests share a server with many short ones?"
covers:
  - "Head-of-line blocking and separate pools for long requests"
  - "Admission by reserved KV bytes instead of request count"
  - "Why prefix caching is the biggest long-context optimisation, and how context length caps batch size"
chapters:
  - { t: "0:00", title: "One 128K request among two hundred chats" }
  - { t: "1:10", title: "Head-of-line blocking and separate pools" }
  - { t: "2:40", title: "Admit by KV bytes, price by cost" }
  - { t: "4:00", title: "Prefix caching and the batch-size cap" }
  - { t: "6:00", title: "The engineer's view: capacity planning in disguise" }
  - { t: "7:10", title: "Recap" }
recap:
  - "A long prefill stalls every decode batched with it unless prefill is chunked, and chunking stretches the long request's own TTFT; many deployments route long requests to a separate pool."
  - "Admission must weigh requests by expected KV bytes: one 128K request on the Cloud-tier example reserves as much KV as sixty-four 2K-token chats."
  - "Prefix caching is the biggest long-context optimisation, because a hit removes the prefill entirely; compressions that break reuse must be weighed against lost hit rate."
  - "At long context, batch size is capped by KV bytes read per step, so capacity planning must use the distribution of context lengths, not its mean."
---

The previous lessons treated one long request at a time. A real server mixes them: a few documents of 100K tokens or more among hundreds of short chats. This lesson collects what that mix does to scheduling, admission, pricing, caching and capacity, using the Cloud-tier numbers from [Lesson 22.2](../l02-the-long-context-cost-model/) (Qwen3-8B in BF16 on one H100: 0.30 GB of KV for a 2K chat, 19.3 GB for a 128K document, 14.5 s of prefill at 128K).

## Head-of-line blocking

A 128K prefill takes seconds. Without chunking, every decode in the batch stalls for its full duration: two hundred chat users see their streams freeze for about 15 seconds. This is head-of-line blocking, one slow job delaying everything behind it.

Chunked prefill ([Week 19](../../w19/), Sarathi-Serve) splits the long prompt into chunks and mixes one chunk into each engine step, so every decode keeps moving. That bounds the stall per step but stretches the long request's own TTFT, because it now shares every step with the decodes.

Many deployments go further and route long requests to a separate pool, built with smaller batches and chunked prefill, or send them to prefill instances in a disaggregated design ([Week 27](../../w27/)). The cost is fragmentation: each pool needs its own headroom.

## Admit by KV bytes, price by cost

A gateway that limits concurrent requests ([Week 8](../../w08/)) treats every request as one unit. At long context that is wrong by orders of magnitude. One 128K request reserves 19.3 GB of KV, as much as 131,072 / 2,048 = 64 chats of 2K tokens. A count-based limit of "200 concurrent requests" can admit three long documents and run out of memory with most of the count unused.

Admission must weigh requests by expected KV bytes: the prompt length is known at arrival, and the maximum output length bounds the rest. [Exercise 22.2](../ex02-kv-budget-mixed-workload/) shows how 5% long requests can take almost half of the KV pool.

Pricing follows cost. Providers commonly charge more per token beyond a context threshold, and discount cached input tokens. Both follow directly from this week: the first from the quadratic prefill and the per-request KV, the second from the prefix cache.

## Prefix caching is the biggest optimisation

For repeated documents, a prefix-cache hit removes the prefill entirely: no 14.5 seconds, no quadratic term. No kernel, sparse pattern or parallel split comes close. That is why compressions that break reuse (query-aware eviction, sliding-window layers without checkpoints) must be weighed against lost hit rate, and why tiered KV stores ([Week 20](../../w20/)) matter most for long contexts.

## Decode bandwidth caps batch size

At short context, weights dominate the bytes of a decode step, and batching shares them. At long context, each request's own KV dominates. Compare the batch sizes at which KV reads equal the 16 GB of weights:

| Context per request | KV per request | Batch at which KV reads equal weight reads |
|---|---|---|
| 2K | 0.30 GB | about 53 |
| 128K | 19.3 GB | below 1 |

At 128K a single request already reads more KV than weights, so batching adds almost nothing. Concretely: 64 chats of 2K tokens take about 10.5 ms per step and produce about 6,100 tokens per second; 3 documents of 128K take about 22 ms per step and produce about 136 tokens per second. The throughput-optimal batch at 128K is far smaller than at 2K, and capacity planning ([Week 30](../../w30/)) must use the context-length distribution of real traffic, not its mean.

<div class="keyidea">At long context, memory and bandwidth are spent per request, so every operational decision (admission, routing, pricing, capacity) must be made in KV bytes and context-length percentiles, not in request counts and averages.</div>

## The engineer's view

<div class="lens"><h4>Long context is a capacity-planning problem disguised as a model feature</h4><p style="margin:0">Product teams see "supports 1M tokens" on a model card; operators see a request that reserves 155 GB of KV, holds a GPU for minutes of prefill, and halves the decode speed of everyone it is batched with. Treat context length as a first-class dimension of every capacity, admission and pricing decision: size the KV pool from the distribution of context lengths (P50 and P99, not the mean), admit by reserved KV bytes, route long requests to pools built for them, and alert on prefix-cache hit rate, which is the cheapest long-context accelerator you have. And treat any lossy KV optimisation as a model release: it ships behind an evaluation that includes your real multi-turn traffic, with a canary (<a href="../../w09/">Week 9</a>) and a quality metric on the dashboard, not just latency.</p></div>

## Go deeper

<ul class="reads">
<li><span class="tag">Book</span><a href="https://jax-ml.github.io/scaling-book/inference/">How to Scale Your Model: Transformer Inference</a> (Austin et al., Google DeepMind, 2025): rooflines for prefill and decode including the KV term; work its exercises with long contexts.</li>
<li><span class="tag">Paper</span><a href="https://usenix.org/conference/fast25/presentation/qin">Mooncake: Trading More Storage for Less Computation</a> (Qin et al., FAST 2025): a KV-centric serving architecture with long-context prefill handling and a disaggregated KV store.</li>
</ul>

The last lesson steps back to the research frontier: what is settled, what is contested, and what is still open.
