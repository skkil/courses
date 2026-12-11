---
course: "ml-systems"
week: 21
kind: "lesson"
order: 3
title: "What lossless means in production, and acceptance as distance"
minutes: 7
summary: "What can still make a speculative engine's output differ from plain decoding, and what does the acceptance probability measure?"
covers:
  - "Explain why greedy outputs can diverge with speculation even though the rule is exact"
  - "Name the sampling transforms that must enter p, and the cost of getting this wrong"
  - "Tell lossy acceptance variants apart from exact ones"
  - "Relate acceptance to total variation distance and to temperature"
chapters:
  - { t: "0:00", title: "The hook: a CI golden-output test fails after enabling speculation" }
  - { t: "1:00", title: "Caveat 1: numerics and batch invariance" }
  - { t: "2:20", title: "Caveat 2: apply every sampling transform to p" }
  - { t: "3:30", title: "Caveat 3: lossy variants" }
  - { t: "4:20", title: "Acceptance is one minus total variation distance" }
  - { t: "6:20", title: "Recap" }
recap:
  - "Verification runs the target on several positions at once with different kernel shapes and reduction orders, so BF16 logits can differ in the last bits and greedy outputs can diverge at near-ties."
  - "The distribution p used in the acceptance ratio and the residual must be the one after every logits processor: temperature, top-k, top-p, min-p, penalties and grammar masks."
  - "Relaxed rules such as top-k acceptance or Medusa-2's typical acceptance raise acceptance but are model changes that need quality evaluation."
  - "The acceptance probability at a position is the sum of min(p, q), which equals one minus the total variation distance between target and draft."
  - "Acceptance is high where the next token is predictable and usually drops when the temperature moves away from greedy decoding, so the same server sees different speedups per request."
---

[Lesson 2](../l02-the-acceptance-rule/) proved that the acceptance rule reproduces the target's distribution exactly. Now a realistic scene: you turn on speculation, and a continuous-integration test that compares greedy outputs against stored "golden" outputs starts failing. Is the proof wrong? No, but "lossless" promises less than it sounds. This lesson covers three caveats that matter in production, then shows what the acceptance probability actually measures.

## Caveat 1: numerics and batch invariance

Verification runs the target on k positions at once. That uses different kernel shapes, tile orders and reduction orders than single-token decode. Floating-point addition is not associative, so in BF16 the logits differ in the last bits.

Most of the time this changes nothing. But at a near-tie, where two tokens have almost equal logits, the argmax can flip. A greedy run with speculation can then diverge from a greedy run without it, and from that token on the two texts differ.

This is the batch-invariance issue described in the Thinking Machines write-up on nondeterminism. It is not a flaw in the algorithm: both runs are valid samples from (numerically slightly different) versions of the target. But it does break naive golden-output tests in CI ([Week 9](../../w09/)). Compare outputs by task metrics or by token-level agreement up to the first near-tie, not by exact string match.

## Caveat 2: apply every sampling transform to p

The proof holds for whatever distribution p appears in both the acceptance ratio and the residual. In a real engine, p must be the distribution after every logits processor:

- temperature,
- top-k, top-p and min-p filtering,
- repetition and presence penalties,
- grammar masks for structured output.

An engine that verifies against raw logits while sampling with top-p is no longer exact. The two halves of the proof then use different distributions, and the cancellation fails. [Exercise 1](../ex01-proof-and-a-pitfall/) builds a two-token example in which the buggy engine emits a token that top-p sampling would never produce.

## Caveat 3: lossy variants

Some methods deliberately relax the rule to raise acceptance. Two examples are accepting the draft token if it is anywhere in the target's top-k, and Medusa-2's "typical acceptance" (Lesson 5). vLLM's documentation lists a lossy verification mode separately from the exact ones.

These relaxations can raise throughput. But they turn a systems optimisation into a quality trade-off. Treat them as model changes that need quality evaluation per task, not as free speedups.

<div class="callout"><p style="margin:0">A useful rule for operators: exact speculation needs only performance testing; lossy speculation needs the same quality evaluation as a new model version.</p></div>

## Acceptance as a distance

How often is a draft token accepted? Average the acceptance probability over the draft's own sample:

<div class="formula">P(accept) = Σ<sub>x</sub> q(x)·min(1, p(x)/q(x)) = Σ<sub>x</sub> min(p(x), q(x)) = 1 − TV(p, q)</div>

TV(p, q) is the total variation distance: half the sum of |p(x) − q(x)|, the largest difference in probability that the two distributions assign to any event. The identity Σ min(p, q) = 1 − TV(p, q) holds for any two distributions.

<div class="keyidea">The acceptance rate at a position is one minus the total variation distance between target and draft. Speculation is fast exactly where the draft's distribution overlaps the target's.</div>

This gives a clean intuition. Acceptance is high where the next token is predictable: code, boilerplate, copying from the prompt. It is low where the target is uncertain and the draft is uncertain in a different way.

### Temperature changes acceptance

Raising the sampling temperature flattens p (and the draft's q, which is computed with the same transforms). Here is a five-token example. The target's logits are (4, 3, 1, 0, −1) and the draft's are (3, 2.5, 1.5, 0.5, 0); both pick the same top token.

| Temperature | Target p(top token) | Draft q(top token) | Acceptance Σ min(p, q) |
|---|---|---|---|
| 0 (greedy) | 1.00 | 1.00 | 1.00 |
| 0.3 | 0.966 | 0.836 | 0.871 |
| 0.7 | 0.795 | 0.607 | 0.811 |
| 1.0 | 0.693 | 0.510 | 0.817 |

Leaving greedy decoding costs about 13 to 19 points of acceptance in this example. Beyond that the curve is flat here; whether it keeps falling depends on how the two distributions differ in their tails. Under greedy decoding acceptance is all or nothing: 1 when the two argmaxes agree, 0 when they do not.

The practical consequence: the same server sees different speedups for temperature-0 and temperature-1 requests, and a benchmark run only at temperature 0 flatters speculation.

## Go deeper

<ul class="reads">
<li><span class="tag">Blog</span><a href="https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/">Defeating Nondeterminism in LLM Inference</a> (Thinking Machines Lab, 2025): why different batch and step shapes change floating-point results, which explains greedy divergence under speculation.</li>
<li><span class="tag">Start here</span><a href="https://docs.vllm.ai/en/latest/features/speculative_decoding/">vLLM documentation: Speculative Decoding</a> (vLLM project, 2026): current list of methods (draft model, n-gram, suffix, MTP, EAGLE-3 and others), configuration syntax, and the guidance that gains are largest at low to medium QPS.</li>
</ul>

We now know when a token is accepted and how likely that is. The next lesson turns the acceptance probability into the quantity operators care about: the expected speedup.
