---
course: "ml-systems"
week: 23
kind: "exercise"
order: 5
title: "Read a co-serving paper's evaluation critically"
minutes: 9
summary: "A co-serving paper claims 3x offline throughput with online P99 TPOT within 5% of dedicated serving; which questions should you ask, and which experiments would make the claim convincing?"
covers:
  - "Spotting easy load, weak baselines and missing metrics in a co-serving evaluation"
  - "Designing the experiments that would make a co-serving claim convincing"
chapters:
  - { t: "0:00", title: "The claim and its setup" }
  - { t: "1:10", title: "Load shape and offline workload" }
  - { t: "3:20", title: "Baselines and metrics" }
  - { t: "5:40", title: "Overheads and generality" }
  - { t: "7:20", title: "The experiment list" }
---

## The problem

A co-serving paper reports: "3x offline throughput with online P99 TPOT within 5% of dedicated serving." (TPOT is time per output token, the gap between streamed tokens.) The evaluation uses:

| Aspect | What the paper used |
|---|---|
| Online trace | synthetic Poisson arrivals at 30% of capacity |
| Offline workload | short prompts |
| Baseline | pause offline work whenever any online request is in flight |
| Metric | online P99 TPOT |

Drawing on [Lesson 23.7](../l07-online-offline-co-serving/) (what co-serving systems do and why memory is the harder half) and [Lesson 23.10](../l10-research-frontier/) (why evaluation methodology is an open problem), write:

- the questions you would ask the authors, each with the reason it matters;
- the experiments that would make the claim convincing.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Ask, for each row of the table, whether it makes co-serving easier than it is in production. How much slack does a 30% Poisson load leave?</p></details>

<details class="qz"><summary>Hint 2</summary><p>Lesson 23.7 showed that compute yields in microseconds but KV memory does not. Which part of the setup keeps KV memory small?</p></details>

<details class="qz"><summary>Hint 3</summary><p>A strong evaluation compares against the best existing method, reports more than one tail metric, and counts the costs that the headline number hides.</p></details>

## Worked solution

A model answer, organised by the weakness each point targets:

1. **Load shape.** A Poisson trace at 30% load has few bursts and plenty of slack, so co-serving is easy. Ask for a bursty, diurnal or production trace (the Azure traces, BurstGPT, the Mooncake traces) and a sweep of online load up to saturation. The claim matters most where online load is high and bursty.
2. **Offline workload.** Short prompts hold little KV memory, so preempting offline work costs almost nothing. Ask for long-context offline jobs, where memory reclamation dominates and swap or recompute takes hundreds of milliseconds ([Lesson 23.7](../l07-online-offline-co-serving/)).
3. **Baseline strength.** Pausing offline work on any online request is the weakest reasonable baseline. Ask for comparison with layer-level yielding (ConServe) and production-style preemption (Valve). A 3x gain over a weak baseline may be a small gain over a strong one.
4. **Metric completeness.** P99 TPOT alone hides queueing. Ask for TTFT (time to first token) tails as well, SLO attainment rather than a single percentile, and offline progress lost to preemption (recomputed tokens).
5. **Overheads.** Ask how much memory is reserved for online bursts, and what that reserve does to the offline batch size and throughput. The reserve is stranded capacity.
6. **Generality.** Ask for a second model and a second GPU type. A result on one model and one GPU may depend on that model's KV size or that GPU's bandwidth.

The experiments that would make the claim convincing, in priority order:

1. Replay a production trace at three online loads (for example 30%, 60% and 90% of capacity), reporting online TTFT and TPOT SLO attainment and offline tokens per second.
2. Repeat with a long-context offline workload and report recomputed tokens and memory reserved.
3. Add ConServe-style layer-level yielding and a Valve-style baseline, with the same SLO definitions.
4. Repeat the headline configuration on a second model and a second GPU.

Check the answer against Lesson 23.10: its evaluation open problem lists exactly these differences between papers (metrics, BE workloads, baselines). Each point above closes one of them.

## Takeaway

A co-serving result is only as strong as its hardest condition: bursty load, large KV memory and a strong baseline. When you read or write such a paper, look first at how much slack the setup leaves, because slack is what makes co-serving easy.
