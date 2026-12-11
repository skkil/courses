---
course: "ml-systems"
week: 21
kind: "lesson"
order: 11
title: "Parallel decoding beyond speculation, and the research frontier"
minutes: 8
summary: "What other forms of parallel decoding exist, and what about speculative decoding is settled, contested and still open?"
covers:
  - "Explain how multi-token prediction, diffusion language models and grammar-forced tokens change the decode cost model"
  - "Separate the settled results of the week from the contested ones"
  - "Name four open problems and connect them to research Direction B"
chapters:
  - { t: "0:00", title: "The hook: what if the model wrote a whole block at once?" }
  - { t: "0:50", title: "Multi-token prediction, diffusion LMs and structured outputs" }
  - { t: "3:20", title: "Settled" }
  - { t: "4:20", title: "Contested: speculation under realistic load" }
  - { t: "5:30", title: "Open problems" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Diffusion language models generate a block by iterative denoising, which makes each step compute-heavy, makes the number of steps a quality knob and makes KV caching across steps inexact."
  - "Grammar masks must be applied to both draft and verification, and tokens forced by the grammar can be committed with no model call at all."
  - "Settled: the acceptance rule is exact, low-load speedup is governed by α, γ and c, feature-level drafts beat separate draft models on cost per accepted token, and lookup drafts are nearly free."
  - "Contested: how much speculation helps under realistic high load, and whether lossy acceptance is acceptable in production."
  - "Open: per-request per-step speculation policy, speculation in disaggregated decode pools, a common cost model for non-LLM generative models, and fleet-level accounting."
---

[Lesson 10](../l10-long-context-and-control/) treated speculation length as a control variable. Speculation is one way to make decoding less sequential; there are others that change the cost model more radically. This last lesson surveys them, then sorts the week's material into what is settled, what is contested and what is open.

## Beyond speculation: other forms of parallel decoding

**Multi-token prediction as a training objective.** MTP heads ([Lesson 5](../l05-learned-drafts/)) blur the line between model and draft: the model is trained to predict several tokens, and the extra heads become a draft for free. The open question is how many heads, and which head architecture, give the best acceptance per unit of training cost.

**Diffusion language models.** These generate a block of tokens by iterative denoising rather than left to right. LLaDA (Nie et al., 2025) trained an 8B masked-diffusion LM from scratch that is competitive with autoregressive models of similar size on many benchmarks. For serving, a diffusion LM changes the cost model completely:

- Each denoising step processes the whole block, so steps are compute-heavy, which suits batch 1.
- The number of steps is a quality knob, not a fixed property of the output length.
- KV caching across steps is not exact, because tokens in the block keep changing.

Hybrid designs that use a block-parallel drafter inside an autoregressive verifier have reached the engines. Both vLLM (<code>dflash</code>) and llama.cpp (<code>draft-dflash</code>) list such a drafter type at the time of writing. Treat them as drafts with very large γ and correspondingly sensitive break-even points: by Lesson 9's arithmetic, large γ crosses the compute knee at a much smaller batch.

**Structured outputs.** A grammar mask ([Week 7](../../w07/)) must be applied to both the draft and the verification ([Lesson 3](../l03-lossless-in-practice/)). In return, tokens the grammar forces (a JSON key the schema fixes, for example) can be committed with no model call at all. XGrammar and llguidance make the mask cheap enough that this composition is practical.

## Settled

- The acceptance rule is exact.
- Expected speedup at low load is governed by α, γ and c.
- Feature-level drafts (the EAGLE family, MTP heads) dominate separate draft models on cost per accepted token.
- Lookup-based drafts are nearly free and excellent on copy-heavy work.
- All major engines support several methods.

## Contested

**How much speculation helps under realistic high load.** EAGLE-3's own batch-64 number (1.38x) and the idealised table of Lesson 9 say "modestly, then negatively". MagicDec argues that long-context traffic keeps decode memory-bound and speculation profitable at large batches. Both are right in their regimes. Papers frequently evaluate at batch 1 and temperature 0, which flatters speculation; [Exercise 6](../ex06-critique-an-evaluation/) practises spotting this.

**Whether lossy acceptance rules are acceptable for production.** They raise throughput but turn a systems optimisation into a quality trade that must be evaluated per task.

<div class="keyidea">The algorithm is settled; the policy is not. What remains open is deciding, per request and per moment, whether and how to speculate, and how that interacts with batching, disaggregation and the fleet.</div>

## Open

- **Per-request, per-position control.** TurboSpec adapts globally; EAGLE-2 adapts tree shape by confidence; SuffixDecoding adapts speculation length by match confidence. Nobody yet has a policy that jointly decides, per request and per step, the method (lookup versus model draft), the tree width and depth, and whether to speculate at all, given each request's SLO slack and the engine's current position on the roofline.
- **Speculation and disaggregation.** In prefill/decode disaggregated serving ([Week 27](../../w27/)), the decode pool runs large batches by design, which is where speculation hurts. Whether decode pools should run smaller batches with speculation or larger ones without, at the same cost, has not been studied with real traces.
- **Speculation for non-LLM generative models.** Speculative ideas for diffusion image models and for VLA action decoding ([Week 33](../../w33/)) exist in isolated papers but lack a common cost model.
- **Fleet-level accounting.** A draft head costs memory on every replica. At fleet scale the question becomes how many replicas to run with speculation on, which connects directly to research Direction B on the [Research tab](../../research/).

Two of these are written up as research questions with a first experiment on the week page: see the [open problems](../#open-problems), where you can keep notes.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2502.09992">Large Language Diffusion Models</a> (Nie et al., 2025): LLaDA, a masked-diffusion LM trained from scratch; read it to understand how parallel denoising changes the serving cost model.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2404.19737">Better and Faster Large Language Models via Multi-token Prediction</a> (Gloeckle et al., ICML 2024): multi-token prediction as a training objective and its use for faster inference.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2411.15100">XGrammar: Flexible and Efficient Structured Generation Engine for Large Language Models</a> (Dong et al., MLSys 2025): grammar masks cheap enough to compose with speculation and batching.</li>
</ul>

That completes the theory. In the lab you measure acceptance and speedup on your own machine, starting with [Lab 1](../lab01-setup-and-draft-cost/): pinning the engine, choosing the models and measuring the draft cost c.
