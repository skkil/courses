---
course: "ml-systems"
week: 22
kind: "lesson"
order: 7
title: "Query-aware eviction and the next-question problem"
minutes: 9
summary: "How do SnapKV and DuoAttention decide what to keep, and why does compression that depends on the question fail when a cached document gets a second question?"
covers:
  - "SnapKV's observation window, pooling and per-head selection"
  - "DuoAttention's static split into retrieval heads and streaming heads"
  - "Why query-aware eviction conflicts with prefix caching, and what SCBench found"
chapters:
  - { t: "0:00", title: "Let the question choose" }
  - { t: "0:50", title: "SnapKV step by step" }
  - { t: "3:10", title: "DuoAttention: retrieval heads and streaming heads" }
  - { t: "4:50", title: "The catch: the next question is unknown" }
  - { t: "6:40", title: "SCBench: what survives multi-turn reuse" }
  - { t: "8:20", title: "Recap" }
recap:
  - "SnapKV scores each prompt position by the attention it receives from an observation window of the last prompt tokens, pools the scores, and keeps the top positions per head."
  - "DuoAttention finds retrieval heads once, offline, keeps full KV only for them and a sink-plus-window cache for the streaming heads; the decision does not depend on the query."
  - "Query-aware selection keeps what the current question needs, so a cached, compressed document can fail a later, different question."
  - "SCBench found that methods with sub-O(n) memory degrade under multi-turn reuse of a shared context, while methods that keep O(n) memory and reduce prefill compute stay robust."
---

[Lesson 22.6](../l06-sinks-and-heavy-hitters/) ended with a weakness of heavy hitters: accumulated scores look backwards. A better signal is the question itself. This lesson covers two influential answers, one that lets the question pick the tokens and one that makes a fixed choice per head, and then the result that matters most this week for anyone who runs a server.

## SnapKV: let the question choose

SnapKV (Li et al., NeurIPS 2024) starts from an observation. Each head's attention pattern over the prompt is already visible in an **observation window**: the last few prompt tokens, which in a typical benchmark prompt are the question. The tokens the question looks at during prefill are the tokens the answer will need during decode.

The method, step by step:

1. Run prefill as usual. For the last w<sub>obs</sub> prompt tokens (the observation window, for example 32), collect their attention weights over all earlier positions.
2. Sum those weights per position (and per head): a score for how much the question looks at each token.
3. Pool the scores with a small max-pooling kernel (the lab uses width 7), so that neighbours of an important token are kept too. A fact spans several tokens; keeping one digit of a pass key is useless.
4. Keep the top-scoring positions per head, plus the observation window itself, up to the budget. Evict the rest.
5. Decode with the compressed cache.

The paper reports 3.6x faster generation and 8.2x better memory efficiency at 16K tokens, comparable accuracy on 16 long-sequence datasets, and 380K tokens of context on one A100-80GB. Variants allocate different budgets per layer (PyramidKV) or per head. The lab's <code>snap</code> policy is a simplified version that scores positions summed over all layers and heads ([Lab 22.3](../lab03-eviction-harness/)).

## DuoAttention: retrieval heads and streaming heads

DuoAttention (Xiao et al., ICLR 2025) takes a different route. It found that only some heads need the whole context; these are **retrieval heads**. The others behave like StreamingLLM and only need the sinks and recent tokens; these are **streaming heads**.

1. Offline, once per model, run a small optimisation on synthetic data that decides, head by head, whether a sink-plus-window cache is enough.
2. At serving time, keep full KV for retrieval heads and a sink-plus-window cache for streaming heads.

Reported results: up to 2.55x memory reduction for multi-head attention models and 1.67x for GQA models, decoding speedups up to 2.18x and 1.50x respectively. Combined with quantisation, it runs Llama-3-8B decoding at 3.3M tokens on one A100.

Its appeal for serving is that the decision is static per head. It does not look at the query, so whatever the next question is, the retrieval heads still see the whole context.

## The catch: the next question is unknown

SnapKV-style selection is query-aware: the tokens kept are the ones the current question looks at. That is excellent for a single-turn benchmark, where the question sits at the end of the prompt.

Real serving often looks different. A long document is prefilled once and cached ([Week 20](../../w20/)). Then many different questions arrive later, in the same conversation or from other users who share the prefix. If the cache was compressed using question 1, question 2 may need exactly the tokens that were thrown away.

<div class="keyidea">Compression that depends on the question is accurate for the question it saw and fragile for the next one. In a server with prefix caching, the next question is the normal case, not an edge case.</div>

Here is the failure in miniature, the one you reproduce in the lab:

| Step | Single-turn benchmark | Cached document, later question |
|---|---|---|
| Prefill | document + question | document only |
| Observation window | the question | the last sentences of the document |
| What gets kept | tokens the question attends to | tokens the document's ending attends to |
| Question arrives | already accounted for | after compression; its tokens may be gone |

## SCBench: what survives multi-turn reuse

SCBench (Li et al., ICLR 2025) evaluated long-context methods in exactly this shared-context, multi-turn setting. Three findings matter for a server engineer:

1. **Methods with sub-O(n) memory degrade in multi-turn use.** That is eviction: once the cache holds fewer than n entries, later turns lose information they needed.
2. **Methods that keep O(n) memory but reduce prefill computation stay robust.** Sparse prefill keeps every KV entry, so nothing is lost for the next question.
3. **Dynamic sparsity beats static patterns.** Choosing what to read per query, without deleting, works better than a fixed pattern.

This is the most important result of the week for a server engineer, and [Lab 22.4](../lab04-question-arrives-later/) reproduces it in miniature. It does not say that eviction is useless; it says that eviction and prefix caching pull in opposite directions, and that a single-turn benchmark cannot tell you which one wins on your traffic.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2412.10319">SCBench: A KV Cache-Centric Analysis of Long-Context Methods</a> (Li et al., ICLR 2025): evaluates long-context methods under shared context and multi-turn reuse; read the findings on sub-O(n) memory methods before deploying any eviction.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2404.14469">SnapKV: LLM Knows What You are Looking for Before Generation</a> (Li et al., NeurIPS 2024): observation-window selection with pooling; the method the lab emulates.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2410.10819">DuoAttention: Efficient Long-Context LLM Inference with Retrieval and Streaming Heads</a> (Xiao et al., ICLR 2025): static per-head split between full and streaming caches.</li>
</ul>

The next lesson looks at the two families that keep every token: storing entries in fewer bits, and reading only some of them per step.
