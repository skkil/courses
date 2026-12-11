---
course: "ml-systems"
week: 22
kind: "lesson"
order: 1
title: "Why long context breaks a chat-tuned server"
minutes: 7
summary: "Why is a 128K-token request not just a bigger 2K-token request, and which three costs change shape as the context grows?"
covers:
  - "The three costs of long context and how each one scales"
  - "KV bytes per token for a real model, and what they do to concurrency"
  - "The map of this week: four families of answers and how to test them"
chapters:
  - { t: "0:00", title: "From 2K to a million tokens: where long context comes from" }
  - { t: "1:20", title: "Three costs that scale differently" }
  - { t: "3:00", title: "One number: 144 KiB per token, and 212 chats versus 3 documents" }
  - { t: "4:50", title: "Four families of answers, and the hard part: testing" }
  - { t: "6:10", title: "Recap" }
recap:
  - "Long context changes three costs in different ways: prefill compute grows quadratically, KV memory grows linearly per request, and every decode step reads the whole KV cache."
  - "For Qwen3-8B in BF16, the KV cache costs 147,456 bytes (144 KiB) per token, so a 128K-token context needs about 19.3 GB, more than the 16 GB of weights."
  - "On one 80 GB GPU the same KV pool holds about 212 contexts of 2K tokens but only 3 contexts of 128K tokens, so concurrency collapses."
  - "The answers fall into four families: change the architecture, keep fewer or smaller KV entries, read fewer entries per step, or split the sequence across devices."
  - "Every lossy answer is a model change and needs an evaluation that looks like real serving traffic."
---

Context windows grew from 2K tokens in 2020 to 128K tokens as a routine product feature, and to a million tokens or more at the frontier. This lesson asks a simple question with a surprising answer: if a server already handles thousands of 2K-token chats, why can a handful of 200K-token requests bring it to its knees? The answer is that long context is not a bigger version of short context. It changes the shape of three different costs.

## Where long contexts come from

Several workloads push context length up at the same time. Each one is a real serving pattern, not a benchmark curiosity.

- **Retrieval-augmented question answering** (RAG): the server pastes retrieved documents into the prompt before the question.
- **Code assistants** that read a whole repository, or large parts of it, before they answer.
- **Agents** that accumulate long traces of tool calls and tool outputs over many steps.
- **Multimodal inputs**: images and video become tokens too, and an hour of video is hundreds of thousands of tokens.

All four have something in common that matters later this week: the long part (the documents, the repository, the trace) is often reused across many questions. Keep that in mind; it decides which optimisations are safe.

## Three costs that scale differently

Recall the two phases of LLM inference from [Week 2](../../w02/). **Prefill** processes the whole prompt in one pass and produces the first token; its latency is TTFT (time to first token). **Decode** then produces one token per step; the gap between streamed tokens is TPOT (time per output token). The **KV cache** (the keys and values of every past token, stored per layer so decode does not recompute them) connects the two phases.

Let n be the context length. Three quantities grow with n, each in its own way:

| Cost | How it grows | Why | What it limits |
|---|---|---|---|
| Prefill compute | quadratic in n (above a threshold) | every token attends to every earlier token | TTFT, GPU time per request |
| KV memory | linear in n, per request | one K and one V vector per token, layer and KV head | how many requests fit at once |
| Decode reads per step | linear in n, per request | each new token reads the whole KV cache | TPOT, batch size |

The third row is the least intuitive. In short-context decode, the cost of a step is dominated by reading the model weights, and batching shares that read across all requests in the batch. KV reads are different: each request reads its own cache, so batching cannot share them. At long context they become the dominant cost of a step.

## One number: 144 KiB per token

Let us make this concrete with the running example of the week, Qwen3-8B. Its <code>config.json</code> gives 36 layers, 32 query heads, 8 KV heads and a head dimension of 128. It uses grouped-query attention (GQA): several query heads share one KV head, which we revisit in [Lesson 22.4](../l04-gqa-mla-and-windows/).

The KV cache stores a key and a value (factor 2) for each layer, KV head and head dimension, at 2 bytes per element in BF16:

<div class="formula">KV bytes per token = 2 × L × h<sub>kv</sub> × d<sub>h</sub> × bytes = 2 × 36 × 8 × 128 × 2 = 147,456 B = 144 KiB</div>

Now take one Cloud-tier GPU, an H100 SXM with 80 GB. The model weights in BF16 take about 16 GB, which leaves about 64 GB for KV (ignoring workspace for the moment). The table shows what fits.

| Context per request | KV per request | Requests that fit in 64 GB |
|---|---|---|
| 2K tokens (2,048) | 0.30 GB | about 212 |
| 128K tokens (131,072) | 19.3 GB | 3 |

At 128K tokens, one request's KV cache (19.3 GB) is larger than the whole model (16 GB). A GPU that served two hundred chats at once now serves three documents.

<div class="keyidea">Long context is not more of the same: prefill compute turns quadratic, and KV memory and decode reads turn into per-request costs that batching cannot share. A server sized for short chats fails on capacity, not on speed alone.</div>

## The map of this week

The rest of the week builds the cost model precisely, then walks through four families of answers, then asks how you would know that an answer still works.

<div class="flow"><div><b>Cost model</b><small>Lessons 2 and 3: FLOPs, bytes, tiers</small></div><div><b>Architecture</b><small>Lessons 4 and 5: GQA, MLA, windows, hybrids</small></div><div><b>Fewer or smaller entries</b><small>Lessons 6 to 8: eviction, quantisation, sparse reads</small></div><div><b>Split the sequence</b><small>Lessons 9 and 10: ring, Ulysses, serving</small></div><div class="hot"><b>Does it still work?</b><small>Lessons 11 to 13: evaluation, serving, frontier</small></div></div>

The hard part is the last box. The most popular test, finding a needle in a haystack, is close to useless as a guarantee, and the most memory-efficient compressions fail in exactly the pattern real servers use most: a long document cached once and asked about many times.

The week builds on [Week 5](../../w05/) (KV bytes per token), [Week 19](../../w19/) (chunked prefill), [Week 20](../../w20/) (paged KV, prefix caching and tiering) and [Week 21](../../w21/) (MagicDec's argument that long contexts keep decode memory-bound). It sets up [Week 25](../../w25/) (parallelism and collectives) and [Week 27](../../w27/) (disaggregated prefill and decode).

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://kipp.ly/transformer-inference-arithmetic/">Transformer Inference Arithmetic</a> (kipply, 2022): the counting of FLOPs and bytes per token that Lessons 22.2 and 22.3 extend to long contexts.</li>
<li><span class="tag">Book</span><a href="https://jax-ml.github.io/scaling-book/inference/">How to Scale Your Model: Transformer Inference</a> (Austin et al., Google DeepMind, 2025): rooflines for prefill and decode including the KV term; work its exercises with long contexts.</li>
</ul>

Next, we turn the three costs into formulas and put real numbers on them for the Cloud tier.
