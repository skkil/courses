---
course: "ml-systems"
week: 21
kind: "exercise"
order: 2
title: "Find the optimal draft length and prove it is unique"
minutes: 11
summary: "For a cheap draft with c = 0.1, which draft length maximises the speedup at α = 0.6 and α = 0.85, and why does S(γ) have exactly one peak?"
covers:
  - "Evaluate S(α, γ, c) to find the best integer draft length"
  - "Prove that S is unimodal in γ and state the optimality condition"
chapters:
  - { t: "0:00", title: "The question: how long should the draft be?" }
  - { t: "1:00", title: "Evaluating S around the peak" }
  - { t: "3:30", title: "The derivative of log S" }
  - { t: "6:00", title: "Why there is exactly one peak" }
  - { t: "9:00", title: "The optimality condition and a check" }
---

## The problem

This exercise practises the speedup model of [Lesson 4](../l04-the-speedup-model/):

<div class="formula">S(α, γ, c) = (1 − α<sup>γ+1</sup>) / ((1 − α)(γc + 1))</div>

| Given | Value |
|---|---|
| Relative draft cost c | 0.1 |
| Acceptance α | 0.6 and 0.85 |

(a) For each α, find the integer γ that maximises S, and the resulting S.

(b) Argue that S(γ) is unimodal for fixed α and c (it rises, then falls, with a single peak), and give a condition for the optimum.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Tabulate the numerator 1 − α<sup>γ+1</sup> and the denominator 0.1γ + 1 for γ from 1 to 10; the peak is where the numerator's growth stops keeping up with the denominator's.</p></details>

<details class="qz"><summary>Hint 2</summary><p>Treat γ as continuous and differentiate log S. Write L = −ln α > 0 so that α<sup>γ+1</sup> = e<sup>−L(γ+1)</sup>.</p></details>

<details class="qz"><summary>Hint 3</summary><p>The sign of the derivative is the sign of g(γ) − c, where g(γ) = L·α<sup>γ+1</sup>(cγ + 1)/(1 − α<sup>γ+1</sup>). Show that g is strictly decreasing; then the sign can change at most once.</p></details>

## Worked solution

**Part (a).**

1. *Evaluate S near the peak for α = 0.6.* Using 1 − α<sup>γ+1</sup> over (1 − α)(0.1γ + 1) = 0.4(0.1γ + 1):
   - γ = 2: (1 − 0.216) / (0.4 × 1.2) = 0.784 / 0.48 ≈ 1.633
   - γ = 3: (1 − 0.1296) / (0.4 × 1.3) = 0.870 / 0.52 ≈ 1.674
   - γ = 4: (1 − 0.0778) / (0.4 × 1.4) = 0.922 / 0.56 ≈ 1.647

   **For α = 0.6 the best draft length is γ = 3, with S ≈ 1.67.**

2. *Evaluate S near the peak for α = 0.85.* Now (1 − α) = 0.15:
   - γ = 6: (1 − 0.85<sup>7</sup>) / (0.15 × 1.6) = 0.679 / 0.24 ≈ 2.831
   - γ = 7: (1 − 0.85<sup>8</sup>) / (0.15 × 1.7) = 0.728 / 0.255 ≈ 2.853
   - γ = 8: (1 − 0.85<sup>9</sup>) / (0.15 × 1.8) = 0.768 / 0.27 ≈ 2.846

   **For α = 0.85 the best draft length is γ = 7, with S ≈ 2.85.**

**Part (b).**

3. *Differentiate log S.* With u = α<sup>γ+1</sup> and L = −ln α, du/dγ = −L·u, so

   d/dγ log S = L·u/(1 − u) − c/(cγ + 1) = [g(γ) − c] / (cγ + 1), with g(γ) = L·u·(cγ + 1)/(1 − u).

   The first term is the marginal gain from drafting one more position; the second is its marginal cost.

4. *Show that g is strictly decreasing.* Take logs: d/dγ log g = c/(cγ + 1) − L/(1 − u).
   - Since 1 − u = 1 − e<sup>−L(γ+1)</sup> < L(γ + 1), we have L/(1 − u) > 1/(γ + 1).
   - Since c ≤ 1, c/(cγ + 1) = 1/(γ + 1/c) ≤ 1/(γ + 1).

   So d/dγ log g < 0: g falls strictly as γ grows.

5. *Conclude unimodality.* The sign of d log S/dγ is the sign of g(γ) − c, and g is strictly decreasing. So the derivative changes sign at most once, from positive to negative. **S(γ) rises up to a single continuous optimum γ&#42; and falls after it** (for any draft with c ≤ 1). The best integer draft length is therefore the floor or the ceiling of γ&#42;. If g(0) ≤ c already, S falls from the start and speculation does not pay at any draft length.

6. *State the optimality condition.* At γ&#42;, g(γ&#42;) = c, that is

   <div class="formula">α<sup>γ&#42;+1</sup>·(−ln α) / (1 − α<sup>γ&#42;+1</sup>) = c / (1 + cγ*)</div>

   Stop drafting when the marginal expected gain of one more position falls to its marginal relative cost. Solving numerically by bisection gives **γ* ≈ 2.98 for α = 0.6 and γ&#42; ≈ 7.21 for α = 0.85**, so the best integers are 3 and 7, matching part (a).

7. *A note on the simplified condition.* If α<sup>γ+1</sup> is small, the factor 1/(1 − α<sup>γ+1</sup>) is close to 1 and the condition becomes α<sup>γ&#42;+1</sup>·(−ln α) ≈ c/(1 + cγ*). That is accurate only when α<sup>γ+1</sup> really is small. For α = 0.6 it gives γ&#42; ≈ 2.65 (close). For α = 0.85, where α<sup>8</sup> ≈ 0.27 is not small, it gives γ&#42; ≈ 4.1, far from the true 7.2. Use the exact condition whenever α is high.

**Sanity check.** Two limits behave as expected. As c → 0 the cost term vanishes, g(γ) − c stays positive and γ&#42; → ∞: a free draft should draft as far as possible. As α grows the gain term g grows at every γ, so γ&#42; rises, consistent with Lesson 4's tables (best γ = 3 at α = 0.5 up to 13 at α = 0.9 for c = 0.05). Also g(0) = L·α/(1 − α) is about 0.77 for α = 0.6 and 0.92 for α = 0.85, both well above c = 0.1, so speculation pays in both cases.

## Takeaway

For any draft cheaper than a target step, the speedup has exactly one best draft length, found where the marginal expected token of one more position equals its marginal cost. Because α moves with the request and position, that optimum moves too, which is why engines stop drafts early or adapt the length at runtime.
