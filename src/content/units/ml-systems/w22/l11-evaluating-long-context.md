---
course: "ml-systems"
week: 22
kind: "lesson"
order: 11
title: "Does it still work? Evaluating long-context quality"
minutes: 8
summary: "Why do needle-in-a-haystack scores overstate long-context ability, and what should a serving team measure before shipping a KV compression or context-extension change?"
covers:
  - "What the needle test measures and why compression methods pass it easily"
  - "What RULER, NoLiMa and Lost in the Middle add"
  - "A four-part evaluation that would catch a harmful KV compression"
chapters:
  - { t: "0:00", title: "The heat map everyone shows" }
  - { t: "1:30", title: "Why the needle is too easy" }
  - { t: "3:00", title: "Harder tests: RULER, NoLiMa, Lost in the Middle" }
  - { t: "5:10", title: "What a serving team should measure" }
  - { t: "7:10", title: "Recap" }
recap:
  - "The needle-in-a-haystack test hides a fact at a chosen depth and asks for it back; it catches broken position scaling and truncated caches but is nearly saturated."
  - "The needle shares exact words with the question, so a single token-matching retrieval head can find it even when much of the context is degraded."
  - "RULER adds multiple needles, multi-hop tracing and aggregation, and NoLiMa removes lexical overlap; many models that ace needle tests fall well short on these."
  - "A KV compression is a model change: evaluate it on tasks beyond lexical matching, in your real serving pattern with several questions per cached context, with long generations, and with quality and system metrics side by side."
---

Lessons [22.4](../l04-gqa-mla-and-windows/) to [22.10](../l10-ulysses-and-serving-cp/) gave four families of answers to the cost of long context. Several of them are lossy, and even exact ones (such as a new position scaling or a new kernel) can have bugs. This lesson asks how you would know that a long-context system still works, and why the most popular test is close to useless as a guarantee.

## Needle in a haystack

The needle-in-a-haystack test inserts a fact ("the pass key is 48213") at a chosen depth in filler text and asks for it back. Sweeping the context length and the depth produces a heat map of accuracy, usually all green in model announcements.

The test is cheap and has caught real bugs: broken RoPE scaling (the model fails beyond its trained length) and truncated caches (the model fails beyond some engine limit). Your lab uses exactly this test ([Lab 22.3](../lab03-eviction-harness/)), because it gives a clean yes or no per trial.

## Why the needle is too easy

The test is also nearly saturated by every modern model, and it is easy for many compression methods. The reason is lexical: the needle shares exact words with the question ("pass key"). A single retrieval head that matches tokens can find it, even if most of the context is degraded or gone.

That makes the needle test a weak signal for exactly the changes this week is about. An eviction policy that keeps the tokens the question attends to will keep the needle, because the question attends to its own words. It says nothing about questions that need several facts, counting, or an association the question does not spell out.

<div class="keyidea">A needle test checks one easy, lexical retrieval. Passing it is necessary but nearly worthless as evidence that a compression or context-extension change preserved long-context ability.</div>

## Harder tests

Three lines of work show how much the needle hides.

| Benchmark | What it adds | Key finding |
|---|---|---|
| RULER (Hsieh et al., COLM 2024) | multiple needles, multi-hop variable tracing, aggregation (count the most frequent words) | of 17 models claiming 32K or more, only about half performed satisfactorily at 32K despite near-perfect needle scores |
| NoLiMa (Modarressi et al., ICML 2025) | no lexical overlap between question and needle; the model must make a latent association | 11 of 13 models claiming at least 128K fell below half their short-context score at 32K |
| Lost in the Middle (Liu et al., TACL 2024) | multi-document question answering with the relevant document at different positions | accuracy is highest at the start or end of the context and drops in the middle |

An example of the NoLiMa idea: the needle says that a character lives next to a famous opera house, and the question asks which character has been to a certain city. Nothing in the question matches the needle's words; the model has to know where the opera house is. Token matching cannot shortcut that.

## What a serving team should measure

A KV compression or a context-extension change is a model change. Ship it like one. The evaluation must cover four things:

1. **Tasks that require more than lexical matching.** Use RULER's multi-hop and aggregation tasks and NoLiMa-style questions, at the context lengths you actually serve.
2. **The serving pattern you actually run.** Especially shared context with several questions arriving after the cache is built, the setting of SCBench ([Lesson 22.7](../l07-query-aware-eviction/)). Ask the second and third questions, not only the first.
3. **Long generation.** Benchmark answers are often short. SCBench reports attention distribution shift during long outputs, so test summaries and reports of 1,000 tokens or more.
4. **Quality and system metrics together.** Report accuracy next to TTFT, TPOT, KV bytes per request and maximum concurrency, so that every saving has its price beside it.

A method that looks lossless on single-turn needle tests and fails on the second question about the same document is the most common failure in this area. [Exercise 22.5](../ex05-critique-compression-paper/) turns this list into a review checklist for a real-looking paper claim.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2404.06654v2">RULER: What's the Real Context Size of Your Long-Context Language Models?</a> (Hsieh et al., COLM 2024): multi-needle, multi-hop and aggregation tasks; the minimum bar beyond needle tests.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2502.05167">NoLiMa: Long-Context Evaluation Beyond Literal Matching</a> (Modarressi et al., ICML 2025): needles without lexical overlap, and how quickly models degrade.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2307.03172v3">Lost in the Middle: How Language Models Use Long Contexts</a> (Liu et al., TACL 2024): position-dependent accuracy in multi-document question answering.</li>
<li><span class="tag">Code</span><a href="https://github.com/nvidia/RULER">RULER</a> (NVIDIA): the benchmark code; use it to evaluate any compression or context-extension change you deploy.</li>
</ul>

Quality is one side. The next lesson turns to the operational side: what long requests do to a server that also serves short ones.
