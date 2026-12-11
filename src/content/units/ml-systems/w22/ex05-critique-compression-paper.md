---
course: "ml-systems"
week: 22
kind: "exercise"
order: 5
title: "Critique a KV-eviction paper before deploying it"
minutes: 9
summary: "Given a paper that claims 8x KV reduction with under 1% accuracy loss, list what to check before deploying it behind a prefix cache, with one experiment per check."
covers:
  - "Turning a headline result into a deployment checklist"
  - "Designing one experiment per risk: reuse, task difficulty, long outputs, system cost, baselines, own data"
chapters:
  - { t: "0:00", title: "The claim and why it is not enough" }
  - { t: "1:30", title: "Reuse and task difficulty" }
  - { t: "4:00", title: "Long outputs and system accounting" }
  - { t: "6:00", title: "Baselines and your own data" }
  - { t: "7:50", title: "The checklist as a whole" }
---

## The problem

This exercise practises [Lesson 22.7](../l07-query-aware-eviction/) and [Lesson 22.11](../l11-evaluating-long-context/).

A KV-eviction paper reports: "8x KV reduction with under 1% accuracy loss on LongBench and 100% needle-in-a-haystack retrieval up to 128K."

You are considering it for Project B's document question-answering app ([Projects tab](../../projects/)), which sits behind a prefix cache: each document is prefilled once and cached, and users ask several questions about it. List what you would check before deploying, and give the experiment for each check.

Produce: a numbered list of checks, each with the risk it addresses and a concrete experiment.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Ask how the method chooses what to keep, and whether that choice depends on the question present at compression time.</p></details>

<details class="qz"><summary>Hint 2</summary><p>Ask what the benchmarks actually test: what kind of retrieval, how long the answers are, and on which model.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Ask how "8x" was measured, and what it costs in kernels and latency on a real paged engine.</p></details>

## Worked solution

A model answer has six checks.

1. **Query dependence.** Does selection use the question, for example through an observation window? If so, the app's prefix cache is exactly the failure case. Experiment: the SCBench setting. Compress once, ask several different questions, and measure accuracy on the second and third, not only the first.
2. **Task difficulty.** Needle tests are lexical, so a token-matching head passes them even when much of the context is lost. Experiment: run RULER's multi-hop and aggregation tasks and a NoLiMa-style subset at the context lengths you serve.
3. **Long generation.** LongBench answers are short, and attention shifts during long outputs. Experiment: summaries and reports of 1,000 tokens or more, scored against full-cache outputs.
4. **System accounting.** Is the 8x measured in bytes on a real paged engine, including metadata, per-head variable budgets and fragmentation? Does it require attention scores that break FlashAttention? Experiment: implement it in the engine you run and compare end-to-end TTFT, TPOT and maximum concurrency, not only memory.
5. **Interaction with GQA and quantisation.** Savings measured on multi-head models shrink on GQA models, and FP8 KV already halves memory safely. Experiment: test on the model you serve, with FP8 KV as the baseline rather than BF16, at equal bytes.
6. **Your own data.** Benchmarks are not your users. Experiment: run the app's real documents and questions, with human-checked answers, at the budget you would deploy, and ship behind a canary with a quality metric on the dashboard.

Sanity check: every item answers the question "what could make an 8x, under-1% result false for this app?". Items 1 to 3 attack the accuracy claim (wrong setting, easy tasks, short outputs), items 4 and 5 attack the 8x (wrong accounting, wrong baseline), and item 6 attacks generalisation. A claim that survives all six is worth deploying; one that fails item 1 is not, whatever its other numbers.

## Takeaway

A compression result is only as good as the setting it was measured in. Before deploying, reproduce the setting you actually run (cached context, several questions, long outputs, your model, a safe baseline), and treat the change as a model release.
