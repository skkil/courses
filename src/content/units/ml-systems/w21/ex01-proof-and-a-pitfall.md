---
course: "ml-systems"
week: 21
kind: "exercise"
order: 1
title: "Show that verifying against unfiltered logits breaks top-p"
minutes: 8
summary: "If an engine computes the acceptance ratio from the unfiltered softmax but samples rejections from the top-p distribution, what does it actually emit?"
covers:
  - "Locate where the exactness proof needs one and the same p"
  - "Build a two-token counterexample and compute the buggy output distribution"
chapters:
  - { t: "0:00", title: "The question: a plausible engine bug" }
  - { t: "1:00", title: "Where the proof uses p twice" }
  - { t: "3:00", title: "A two-token counterexample, step by step" }
  - { t: "6:00", title: "The answer, the fix and a check" }
---

## The problem

This exercise practises the proof of [Lesson 2](../l02-the-acceptance-rule/) and the second caveat of [Lesson 3](../l03-lossless-in-practice/).

An engine serves a request with top-p sampling. It has a bug: when it decides whether to accept a draft token, it computes the ratio p(x)/q(x) with p taken from the unfiltered softmax p<sub>u</sub>. When it resamples after a rejection, it uses the residual built from the filtered top-p distribution p<sub>f</sub>:

<div class="formula">accept with min(1, p<sub>u</sub>(x)/q(x)); on rejection sample from max(0, p<sub>f</sub>(x) − q(x)) / Σ<sub>y</sub> max(0, p<sub>f</sub>(y) − q(y))</div>

(a) Show that the output is, in general, no longer distributed as top-p sampling from the target, p<sub>f</sub>.

(b) Make the error concrete with a two-token vocabulary {a, b}: target unfiltered p<sub>u</sub> = (0.8, 0.2), top-p with threshold 0.75, draft q = (0.5, 0.5). Compute the probability that the buggy engine emits each token, and compare with p<sub>f</sub>.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Write P(x) = (probability x is drafted and accepted) + P(reject) × r(x), as in the proof. Which distribution appears in each term?</p></details>

<details class="qz"><summary>Hint 2</summary><p>The proof works because P(reject) equals the residual's normaliser. Compute both with the bug: one depends on p<sub>u</sub>, the other on p<sub>f</sub>.</p></details>

<details class="qz"><summary>Hint 3</summary><p>For (b): top-p with threshold 0.75 keeps the smallest set of top tokens whose probability reaches 0.75. Token a alone has 0.8, so p<sub>f</sub> = (1, 0).</p></details>

## Worked solution

**Part (a).**

1. *Write the emitted probability with the bug.* A token x is emitted if it is drafted and accepted, or if a rejection happens and x is resampled:

   P(x) = q(x)·min(1, p<sub>u</sub>(x)/q(x)) + P(reject)·r<sub>f</sub>(x) = min(p<sub>u</sub>(x), q(x)) + P(reject)·r<sub>f</sub>(x).

2. *Compute the rejection probability.* Acceptance uses p<sub>u</sub>, so P(reject) = 1 − Σ<sub>y</sub> min(p<sub>u</sub>(y), q(y)).

3. *Compute the residual's normaliser.* The residual uses p<sub>f</sub>, so its normaliser is Σ<sub>y</sub> max(0, p<sub>f</sub>(y) − q(y)) = 1 − Σ<sub>y</sub> min(p<sub>f</sub>(y), q(y)).

4. *See why the proof fails.* In the correct proof these two numbers are equal and cancel, leaving P(x) = p(x). Here they differ whenever Σ min(p<sub>u</sub>, q) ≠ Σ min(p<sub>f</sub>, q), and the first term is min(p<sub>u</sub>(x), q(x)) rather than min(p<sub>f</sub>(x), q(x)). So **P(x) ≠ p<sub>f</sub>(x) in general**: the emitted distribution is a mixture of the two, and it is not top-p sampling.

**Part (b).**

1. *The filtered target.* Top-p at 0.75 keeps only a (0.8 ≥ 0.75), so **p<sub>f</sub> = (1, 0)**: correct top-p sampling never emits b.

2. *Drafted and accepted, with the bug.* Token a is drafted with probability 0.5 and accepted with min(1, 0.8/0.5) = 1, contributing 0.5. Token b is drafted with probability 0.5 and accepted with min(1, 0.2/0.5) = 0.4, contributing 0.5 × 0.4 = 0.2.

3. *Rejections.* P(reject) = 1 − (0.5 + 0.2) = 0.3. The residual from p<sub>f</sub> is max(0, (1, 0) − (0.5, 0.5)) = (0.5, 0), normalised to (1, 0). Every rejection emits a.

4. *Total.* P(a) = 0.5 + 0.3 × 1 = 0.8 and P(b) = 0.2 + 0 = 0.2.

**The buggy engine emits (0.8, 0.2) instead of (1, 0): token b appears 20% of the time, although top-p sampling from the target never emits it.** In this example the bug silently undoes the top-p filter entirely.

**The fix.** Compute p after every logits processor (temperature, top-k, top-p, min-p, penalties, grammar masks) at every verified position, and use that same p in both the acceptance ratio and the residual. With p = p<sub>f</sub> = (1, 0): a is accepted with probability 1 (contributing 0.5), b with probability min(1, 0/0.5) = 0, and every rejection (0.5) resamples a, giving (1, 0) as required.

**Sanity check.** The buggy output must still be a probability distribution: 0.8 + 0.2 = 1. And the bug cannot matter when no filtering happens: if p<sub>f</sub> = p<sub>u</sub>, the two normalisers in step 3 and step 2 of part (a) coincide and the proof goes through. Here the threshold actually removes a token, so the difference shows.

## Takeaway

The exactness proof holds for whatever single distribution p appears in both the acceptance ratio and the residual. Every sampling transform must be applied before verification, at every position, or "lossless" speculation quietly changes the output.
