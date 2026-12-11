---
course: "ml-systems"
week: 21
kind: "lesson"
order: 1
title: "Idle compute in decode and the draft-verify loop"
minutes: 8
summary: "Why does a decode step leave about 98% of the arithmetic idle, and how can a cheap guesser plus an exact checker turn that idle compute into several tokens per step?"
covers:
  - "Compute the busy fraction of one decode step from bytes, FLOPs and the roofline"
  - "Find how many tokens one step can score before it stops being memory-bound"
  - "Describe the draft, verify, accept, commit loop of speculative decoding"
  - "Place speculation next to continuous batching in the course"
chapters:
  - { t: "0:00", title: "The hook: one decode step keeps the arithmetic busy 2% of the time" }
  - { t: "1:20", title: "Scoring k tokens for the price of one" }
  - { t: "3:20", title: "The same picture on the Cloud tier" }
  - { t: "4:30", title: "Draft, verify, accept, commit" }
  - { t: "6:10", title: "Where the idea came from and the map of the week" }
  - { t: "7:20", title: "Recap" }
recap:
  - "A batch-1 decode step of an 8B model at 4.9 bits per weight on the Entry tier takes about 18 ms of memory time and only about 0.36 ms of arithmetic, so the arithmetic units are busy about 2% of the step."
  - "Because the weight read is shared, a step can score many positions of the same sequence for nearly the price of one, up to the roofline knee: about 50 tokens on the Entry tier at 4.9 bits, about 295 on the Cloud tier with BF16 weights and about 150 with FP8."
  - "Speculative decoding drafts tokens cheaply, verifies all of them with one target forward pass, keeps the longest valid prefix and rolls back the rest, committing between 1 and gamma + 1 tokens per round."
  - "Continuous batching spends idle compute across requests; speculation spends it within one request, so the two compete for the same headroom."
  - "Done correctly, speculation leaves the output distribution unchanged, which makes it an operator's tool rather than a modelling decision."
---

In [Week 3](../../w03/) you computed that a single decode step of an 8B model reads every weight once and performs about two floating-point operations per weight. That is far below the ridge point of the roofline: the memory system is saturated and the arithmetic units are mostly idle. This lesson puts a number on that idle compute and introduces the trick of the week, speculative decoding, which spends it to commit several tokens per step without changing what the model outputs.

## The arithmetic of one decode step

Take an 8B dense model quantised to 4.9 bits per weight. Its weights occupy 8 × 10<sup>9</sup> × 4.9 / 8 bytes, about 4.9 GB. One decode step for one sequence (batch 1) reads all of them and does roughly 2 × 8 × 10<sup>9</sup> = 16 GFLOP of multiply-adds (one multiply and one add per weight).

Run it on the Entry tier: an 8 GB consumer GPU with about 272 GB/s of bandwidth and about 45 TFLOPS effective FP16 (both estimates from the [Hardware tab](../../hardware/)). The two lower bounds on the step time are:

<div class="formula">t_mem ≈ 4.9 GB / 272 GB/s ≈ 18 ms &nbsp;&nbsp;&nbsp; t_compute ≈ 16 GFLOP / 45 TFLOPS ≈ 0.36 ms</div>

The step takes the larger of the two, about 18 ms. The arithmetic units are busy 0.36 / 18, about 2% of that time. The other 98% is spare compute that the provider has already paid for.

## Scoring k tokens for the price of one

Now ask what happens if the same step processes k tokens of the same sequence instead of one. This is exactly what prefill does. The weight read is shared by all k tokens, so t_mem barely changes. The arithmetic grows linearly: t_compute becomes about 0.36k ms.

The step therefore stays memory-bound until its arithmetic intensity (FLOPs per byte read) reaches the ridge point of the roofline. We compute both numbers:

1. Per token in the step, the weight part of the intensity is 2 FLOP per 4.9/8 = 0.6125 bytes, about 3.3 FLOP/byte.
2. The Entry ridge is 45 TFLOPS / 272 GB/s ≈ 165 FLOP/byte.
3. The step stays memory-bound up to 165 / 3.3, roughly 50 tokens.

This is an estimate. It ignores the cost of dequantising 4.9-bit weights and the attention computation, and both move the knee earlier in practice. Still, the conclusion is robust: one step could score dozens of positions for almost the price of one.

<div class="keyidea">A decode step pays for reading the weights, not for the arithmetic. If one forward pass can score several candidate tokens for nearly the price of one, a cheap guesser plus an exact checker can commit more than one token per step.</div>

## The same picture on the Cloud tier

The Cloud tier is an H100 SXM 80 GB with 3.35 TB/s and about 990 dense BF16 TFLOPS. Its ridge is 990 / 3.35 ≈ 295 FLOP/byte.

| Weights | FLOP per byte per token | Tokens per step before the knee |
|---|---|---|
| BF16 (2 bytes per weight) | 1 | about 295 |
| FP8 (1 byte per weight) | 2 | about 150 |
| 4.9 bits on the Entry tier, for comparison | 3.3 | about 50 |

The larger and faster the accelerator, the more idle compute a batch-1 decode step leaves on the table.

## Draft, verify, accept, commit

[Week 19](../../w19/) attacked this waste across requests: continuous batching packs many sequences into one step, so one weight read serves many tokens. This week attacks it within a single request.

We need a way to guess several future tokens cheaply and then check them all in one pass of the big model. The guesser is the **draft**. The big model whose output we want is the **target**. The protocol is a loop:

<div class="flow"><div><b>Draft</b><small>cheap proposer emits γ tokens (or a tree of candidates)</small></div><div class="hot"><b>Verify</b><small>one target forward over the γ+1 positions</small></div><div><b>Accept</b><small>keep the longest valid prefix; resample at the first rejection</small></div><div><b>Commit and roll back</b><small>append accepted tokens; discard KV of rejected ones</small></div></div>

Here γ (gamma) is the draft length, the number of guessed tokens per round. Each round commits between 1 and γ+1 tokens. It commits at least one because the target always produces a correct token at the first rejected position. If every draft token is accepted, the target's output at the last position gives one bonus token, for γ+1 in total.

The remarkable property, proved in the next lesson, is that done correctly this changes nothing about what the model outputs. Speculation is a pure systems optimisation. That makes it an operator's tool rather than a modelling decision, and it also makes it easy to misuse.

At low load it cuts inter-token latency by two to three times. At high load it competes with batching for the same idle compute, and every rejected guess is arithmetic the provider pays for and nobody bills. The question of the week is therefore not only "how does it work" but "when is it worth it, by how much, and who decides".

## Where the idea came from, and the map of the week

The idea is older than LLMs. Stern, Shazeer and Uszkoreit's blockwise parallel decoding (2018) predicted several future positions with extra heads and verified them with the base model under greedy decoding. Leviathan, Kalman and Matias, and independently Chen and colleagues at DeepMind, generalised it in 2022 and 2023 to sampling with an exact acceptance rule. Everything since is a variation on three choices: what the draft is, what shape the guesses take, and how verification is batched.

The lessons follow that structure:

1. This lesson: why the compute is idle and the loop that uses it.
2. Lessons 2 and 3: why the output distribution does not change, and what "lossless" means in production.
3. Lesson 4: the expected speedup from three parameters.
4. Lessons 5 and 6: the design space of drafts, from separate models to EAGLE and n-gram lookup.
5. Lessons 7 and 8: token trees, and the engine plumbing that speculation needs.
6. Lessons 9 and 10: speculation under batching, long contexts and goodput control.
7. Lesson 11: parallel decoding beyond speculation, and the research frontier.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2211.17192">Fast Inference from Transformers via Speculative Decoding</a> (Leviathan, Kalman, Matias, ICML 2023): the acceptance rule, its proof and the speedup formula used throughout this week; read Sections 2 and 3.</li>
<li><span class="tag">Classic paper</span><a href="https://arxiv.org/abs/1811.03115v1">Blockwise Parallel Decoding for Deep Autoregressive Models</a> (Stern, Shazeer, Uszkoreit, NeurIPS 2018): the predict-then-verify idea with extra heads, before LLMs; useful to see how little the core idea changed.</li>
<li><span class="tag">Book</span><a href="https://jax-ml.github.io/scaling-book/inference/">How to Scale Your Model: Transformer Inference</a> (Austin et al., Google DeepMind, 2025): the roofline treatment of decode that underlies Lessons 1 and 9.</li>
</ul>

Next, we prove the surprising claim of this lesson: that a draft of any quality leaves the target's output distribution exactly unchanged.
