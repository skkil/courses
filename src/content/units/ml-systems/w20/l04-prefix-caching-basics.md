---
course: "ml-systems"
week: 20
kind: "lesson"
order: 4
title: "Prefix caching: why it is exact and what it saves"
minutes: 8
summary: "Why can a server reuse the KV of an earlier request's prompt without changing the output, how much time to first token does a hit save, and what do applications do that destroys reuse?"
covers:
  - "Why causal attention makes prefix reuse exact"
  - "Where shared prefixes come from in real traffic"
  - "Estimating TTFT saved as hit tokens / R_prefill on two hardware tiers"
  - "Prompt layouts that break or restore reuse"
chapters:
  - { t: "0:00", title: "The same 3,000 tokens, prefilled again and again" }
  - { t: "1:10", title: "Why reuse is exact: causality" }
  - { t: "2:30", title: "Where shared prefixes come from" }
  - { t: "3:30", title: "Worked example: entry tier and H100" }
  - { t: "5:30", title: "How applications break the cache" }
  - { t: "7:10", title: "Recap" }
recap:
  - "In a decoder-only transformer the KV at position i depends only on tokens 0 to i, so two prompts that share their first k tokens have identical KV for those k positions."
  - "Shared prefixes come from system prompts, few-shot examples, tool definitions, retrieved documents and above all multi-turn chat."
  - "TTFT saved is about hit tokens / R_prefill, plus the queueing that the shorter prefill no longer causes."
  - "Front-truncating chat history, reordering retrieved chunks and putting volatile text early in a prompt all change the prefix and destroy reuse."
---

[Lesson 20.3](../l03-copy-on-write-sharing/) shared one prompt's KV among sequences that run at the same time. Prefix caching goes further: it keeps KV after a request finishes, so that a **later** request with the same beginning can skip that part of its prefill. This lesson establishes why that is correct, how much it saves, and how easily an application can throw the saving away.

## Why reuse is exact

In a decoder-only transformer with **causal attention**, each position attends only to itself and earlier positions. So the key and value vectors at position i are a function of tokens 0 to i and nothing after them. That gives a simple fact:

- If two requests share their first k tokens, their KV for positions 0 to k − 1 is identical, in every layer.
- A server that kept the KV of the first request can hand those k positions to the second request and prefill only the remaining tokens.

This is reuse, not approximation. The output is the same as a full prefill, up to the usual floating-point differences between batch shapes (llama.cpp's documentation notes that logits are not guaranteed bit-for-bit identical, because prompt processing and generation may use different batch sizes).

The condition is strict: the match must start at token 0 and run without a gap. A prompt that shares tokens 100 to 2,000 with a cached prompt, but not tokens 0 to 99, gains nothing, because the KV at position 100 depends on the different tokens before it.

<div class="keyidea">Causality makes the KV of a prompt's first k tokens depend only on those tokens, so any later prompt that starts with the same k tokens can reuse them exactly and prefill only the rest.</div>

## Where shared prefixes come from

Shared prefixes are everywhere in real traffic.

- **System prompts**: every request to one application starts with the same instructions.
- **Few-shot examples and tool definitions**: long, fixed blocks placed before the user's text.
- **Retrieved documents** in retrieval-augmented generation (RAG, as in Project B's `app/`): the same popular documents appear in many prompts.
- **Multi-turn chat**, the largest source: the prompt of turn t is the prompt of turn t − 1, plus the model's answer, plus a new question. Everything except the newest question was already processed.

## How much a hit saves

Prefill time is roughly proportional to the number of tokens computed, at a prefill rate R_prefill (tokens per second). A hit of h tokens removes h tokens of work:

<div class="formula">TTFT saved ≈ hit tokens / R_prefill &nbsp;&nbsp; (plus queueing that the shorter prefill no longer causes)</div>

**Worked example.** A chat session has 3,000 tokens of history and a new 60-token question, so the prompt is 3,060 tokens and the hit is 3,000 tokens. The model is an 8B Llama-style model.

| | Entry tier (4.9 bits/weight, R_prefill ≈ 1,400 tok/s, estimate) | Cloud tier, H100 (BF16, R_prefill ≈ 30,000 tok/s, estimate) |
|---|---|---|
| Cold prefill, 3,060 tokens | 3,060 / 1,400 ≈ 2.2 s | 3,060 / 30,000 ≈ 0.10 s |
| Cached history, 60 new tokens | 60 / 1,400 ≈ 43 ms (the weight read, 4.9 GB / 272 GB/s ≈ 18 ms, is shorter, so compute sets the time) | 60 / 30,000 = 2 ms of compute, but reading 16 GB of weights at 3.35 TB/s takes about 5 ms, so about 5 ms |
| Ratio | about 50 | about 20 |

In both cases TTFT changes by a factor of 20 or more. The short cached prefill is bounded by whichever is slower, compute for the new tokens or one pass over the weights; that is the step-time model from [Week 19](../../w19/).

On the cloud tier the bigger effect is **capacity**. Prefill compute that is never done is GPU time available for other requests, and it no longer blocks the decodes batched with it. Production reports put prefix hit rates for chat and agent workloads high enough that caching is a first-order cost lever, which is why API providers now price cached input tokens lower than fresh ones.

## How applications break the cache

Hit rate is not only an engine property. The application decides whether consecutive prompts actually share a prefix, and several common practices quietly destroy reuse.

- **Front truncation of chat history.** When the conversation fills the context, many clients drop the oldest turns. That changes token 0 onward every turn, so nothing after the system prompt matches. The LMCache report observes that this common practice can roughly halve the prefix hit rate.
- **Reordering retrieved chunks.** A RAG pipeline that sorts chunks by relevance score puts the same chunks in different orders for different queries, so the cache matches only up to the system prompt. A fixed order (for example, by document ID) restores reuse, at a possible quality cost that must be evaluated.
- **Volatile text early in the prompt.** A timestamp, user name or request ID at the start of a system prompt makes every prompt unique from that token on.

The fix for all three is the same principle: put stable content first and volatile content last. Cache-friendly prompt layout is a cheap optimisation that Project B's `app/` should adopt, and the lab asks you to state the rule you would apply.

The next two lessons open the engines and show how vLLM, SGLang and llama.cpp find the longest cached prefix of a new prompt.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2510.09665">LMCache: An Efficient KV Cache Layer for Enterprise-Scale LLM Inference</a> (LMCache team, arXiv 2025): an engine-independent KV layer; read the observations on truncation and hit rates.</li>
<li><span class="tag">Paper</span><b>CacheBlend: Fast Large Language Model Serving for RAG with Cached Knowledge Fusion</b> (Yao et al., EuroSys 2025): reusing non-prefix chunk KV with selective recomputation.</li>
</ul>
