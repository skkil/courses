---
course: "ml-systems"
week: 21
kind: "exercise"
order: 5
title: "Diagnose a slow speculation setup from its log"
minutes: 10
summary: "A llama-server log reports an acceptance rate of 0.42 with eight draft tokens and the measured speedup is 0.93: what is wrong, and which two changes does the model say will help?"
covers:
  - "Tell the log's accepted-over-generated rate apart from the per-position α"
  - "Use S(α, γ, c) to diagnose a measured slowdown and predict the effect of changes"
chapters:
  - { t: "0:00", title: "The question: speculation made it slower" }
  - { t: "1:00", title: "What the log's rate measures" }
  - { t: "3:30", title: "Fitting the model to the measured 0.93" }
  - { t: "6:00", title: "Two changes and their predicted effect" }
  - { t: "8:40", title: "The answer and a check" }
---

## The problem

This exercise practises [Lesson 4](../l04-the-speedup-model/)'s model and the log reading of [Lab 3](../lab03-sweep-and-acceptance/).

A llama-server running a separate draft model on a chat workload shows:

<div class="formula">draft acceptance rate = 0.42 (840 accepted / 2000 generated) &nbsp; with --spec-draft-n-max 8</div>

The measured per-request speedup at concurrency 1 is 0.93: speculation makes decoding 7% slower.

Diagnose the problem and propose two changes, with the effect the model predicts for each. Assume a separate draft model with c around 0.25 unless your diagnosis says otherwise.

## Hints

<details class="qz"><summary>Hint 1</summary><p>The log divides accepted draft tokens by all generated draft tokens. If every round drafts γ tokens, that rate equals (α + α<sup>2</sup> + ... + α<sup>γ</sup>) / γ, which is smaller than α.</p></details>

<details class="qz"><summary>Hint 2</summary><p>Ask which α makes S(α, 8, 0.25) equal 0.93. Then ask what a shorter draft would give at that α.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Check consistency: if the rate 0.42 came from full 8-token drafts, what α and what S would that imply? If that S is far above 0.93, either the drafts stopped early or c is larger than assumed.</p></details>

## Worked solution

1. *What the log's rate is.* It is accepted over generated draft tokens, not the per-position α of the model. Long drafts generate many late-position tokens that are rarely accepted, which drags the ratio down even when early positions are accepted often. So 0.42 is not the α to put in the model.

2. *Fit α to the measured speedup.* With γ = 8 and c = 0.25, S(α, 8, 0.25) = (1 − α<sup>9</sup>) / ((1 − α) × 3). Setting this to 0.93 gives α ≈ 0.65. A per-position acceptance around 0.6 to 0.65 is typical for a small draft on free-form chat.

3. *Diagnose.* Whatever the exact α, the drafts are too long for this workload. Positions 5 to 8 are rarely accepted (0.65<sup>5</sup> ≈ 0.12 for position 5) but always paid, and with a separate draft model each costs c of a target step. Eight draft steps add 8 × 0.25 = 2 target steps of draft time per round, for about 2.8 committed tokens.

4. *Check consistency with the log.* If every round had drafted all 8 tokens, a rate of 0.42 would mean α ≈ 0.80, and the model would predict S(0.80, 8, 0.25) ≈ 1.44, not 0.93. Two explanations reconcile the numbers, and both point at the same fixes. Either many rounds drafted fewer than 8 tokens (early stopping makes the rate closer to α), or c is much larger than 0.25: at α = 0.80, c ≈ 0.46 would produce 0.93. Measuring c ([Lab 1](../lab01-setup-and-draft-cost/)) tells you which.

5. *Change 1: shorter, self-stopping drafts.* Lower <code>--spec-draft-n-max</code> to 2 or 3 and set <code>--spec-draft-p-min</code> (for example 0.6) so the draft stops when its own confidence drops. At α between 0.6 and 0.65 and c = 0.25, the model predicts S(γ = 2) between 1.31 and 1.38, and S(γ = 3) between 1.24 and 1.34. **Predicted effect: about 1.3x instead of 0.93x.**

6. *Change 2: a cheaper draft.* If the draft is relatively expensive because of launch overhead, a smaller draft or an EAGLE-3 head (c near 0.05) moves the optimum to longer drafts: at α = 0.6 the best is γ = 4 with S ≈ 1.92, at α = 0.65 γ = 5 with S ≈ 2.11. **Predicted effect: about 1.9x to 2.1x at the same α.**

7. *Fallback.* If neither helps, turn speculation off for chat and keep n-gram lookup for the document workload, where acceptance is much higher and the draft is nearly free.

**Sanity check.** The fitted model at α = 0.65 also predicts the trend across draft lengths: S rises from 0.93 at γ = 8 to 1.38 at γ = 2, then falls again to 1.32 at γ = 1. A quick experiment with n-max 2, 3 and 4 should therefore show the best speedup at 2 or 3. If instead all three are still below 1, c is far above 0.25 and change 2 is the one that matters.

## Takeaway

Never read a log's acceptance rate as the model's α without knowing the draft length: the rate falls with γ even when the draft is just as good. Fit the model to a measured speedup, then let it tell you whether the draft is too long, too expensive, or both.
