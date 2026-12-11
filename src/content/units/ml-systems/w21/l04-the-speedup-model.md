---
course: "ml-systems"
week: 21
kind: "lesson"
order: 4
title: "Expected speedup from three parameters"
minutes: 9
summary: "Given an acceptance rate, a draft length and a draft cost, how much faster does speculation decode, and which draft length is best?"
covers:
  - "Derive the expected tokens per round as a geometric series"
  - "Derive the speedup S(α, γ, c) and read its structure"
  - "Use the tables to compare a cheap head with a separate draft model"
  - "Explain why a fixed draft length is always a compromise"
chapters:
  - { t: "0:00", title: "The hook: the same acceptance rate, 2.35x or 1.46x" }
  - { t: "1:00", title: "Tokens per round: a geometric series" }
  - { t: "2:40", title: "Time per round and the speedup formula" }
  - { t: "4:20", title: "Worked example: a cheap head versus a separate draft" }
  - { t: "7:00", title: "Three lessons from the tables" }
  - { t: "8:10", title: "Recap" }
recap:
  - "With per-position acceptance α and draft length γ, a round commits on average (1 - α^(γ+1)) / (1 - α) tokens, never more than 1/(1 - α)."
  - "If a draft step costs c target steps and verification costs one step, the speedup is S = (1 - α^(γ+1)) / ((1 - α)(γc + 1))."
  - "Draft cost matters as much as draft quality: at α = 0.7 a head with c = 0.05 reaches 2.35x while a draft with c = 0.25 peaks at 1.46x."
  - "A long draft with mediocre acceptance is slower than no speculation at all."
  - "The best γ rises with α and falls with c, and α varies by request and position, so a fixed γ is always a compromise."
---

[Lesson 3](../l03-lossless-in-practice/) showed that the acceptance probability is the overlap between target and draft. Operators need something else: how much faster does decoding get? This lesson builds the standard three-parameter model from Leviathan et al. The three parameters are the acceptance rate α, the draft length γ and the relative draft cost c.

## Tokens per round

We make one simplifying assumption: each draft position is accepted independently with the same probability α. (Lesson 8 discusses where this breaks.)

A round commits 1 + (the number of leading accepted draft tokens), capped at γ + 1. Count the probability of committing each extra token:

1. The first token is always committed (either an accepted draft or the target's correction): probability 1.
2. The second requires the first draft to be accepted: probability α.
3. The third requires the first two accepted: α<sup>2</sup>, and so on up to α<sup>γ</sup> for the bonus token.

Summing these, a geometric series:

<div class="formula">E[tokens per round] = Σ<sub>k=0..γ</sub> α<sup>k</sup> = (1 − α<sup>γ+1</sup>) / (1 − α)</div>

For example, with α = 0.8 and γ = 3: (1 − 0.8<sup>4</sup>) / 0.2 = (1 − 0.4096) / 0.2 ≈ 2.95 tokens per round. As γ grows the value approaches 1/(1 − α), here 5. No draft length can beat that ceiling.

## Time per round and the speedup

Now the cost side. Let one target decode step take time T. Let one draft step take cT, so c is the relative draft cost (0.05 means a draft step costs 5% of a target step).

A round runs γ draft steps and one verification pass over γ + 1 positions. In the memory-bound regime of [Lesson 1](../l01-idle-compute-in-decode/), that verification costs about T. So a round costs γcT + T.

Plain decoding commits one token per T. Speculation commits E tokens per (γc + 1)T. Dividing gives the speedup:

<div class="formula">S(α, γ, c) = (1 − α<sup>γ+1</sup>) / ((1 − α)(γc + 1))</div>

Read its structure before using it. The numerator saturates at 1/(1 − α) as γ grows, while the denominator grows linearly in γ. So there is an optimal γ: drafting more pays off while the next position's chance of being reached (α<sup>γ+1</sup>) is worth more than its cost c. The optimum rises with α and falls with c.

<div class="keyidea">Speedup is committed tokens per round divided by the round's cost in target steps. The numerator saturates and the denominator keeps growing, so every draft has a best length, and a cheap draft matters as much as an accurate one.</div>

## Worked example: two kinds of draft

The tables evaluate S for two draft costs. All values were computed with the formula above; the last column searches all γ from 1 to 60.

- c = 0.05 is typical of a one-layer EAGLE-style head or a tiny draft.
- c = 0.25 is typical of a separate small model. For example, a 1.7B draft beside an 8B target at the same quantisation has a bytes ratio of about 0.2, and launch overheads push it higher.

<table class="tbl">
<thead><tr><th>α (c = 0.05)</th><th class="n">γ=1</th><th class="n">γ=2</th><th class="n">γ=3</th><th class="n">γ=4</th><th class="n">γ=6</th><th class="n">γ=8</th><th class="n">best γ, S</th></tr></thead>
<tbody>
<tr><td>0.5</td><td class="n">1.43</td><td class="n">1.59</td><td class="n">1.63</td><td class="n">1.61</td><td class="n">1.53</td><td class="n">1.43</td><td class="n">3, 1.63</td></tr>
<tr><td>0.6</td><td class="n">1.52</td><td class="n">1.78</td><td class="n">1.89</td><td class="n">1.92</td><td class="n">1.87</td><td class="n">1.77</td><td class="n">4, 1.92</td></tr>
<tr><td>0.7</td><td class="n">1.62</td><td class="n">1.99</td><td class="n">2.20</td><td class="n">2.31</td><td class="n">2.35</td><td class="n">2.28</td><td class="n">6, 2.35</td></tr>
<tr><td>0.8</td><td class="n">1.71</td><td class="n">2.22</td><td class="n">2.57</td><td class="n">2.80</td><td class="n">3.04</td><td class="n">3.09</td><td class="n">8, 3.09</td></tr>
<tr><td>0.9</td><td class="n">1.81</td><td class="n">2.46</td><td class="n">2.99</td><td class="n">3.41</td><td class="n">4.01</td><td class="n">4.38</td><td class="n">13, 4.67</td></tr>
</tbody></table>

<table class="tbl">
<thead><tr><th>α (c = 0.25)</th><th class="n">γ=1</th><th class="n">γ=2</th><th class="n">γ=3</th><th class="n">γ=4</th><th class="n">γ=6</th><th class="n">γ=8</th><th class="n">best γ, S</th></tr></thead>
<tbody>
<tr><td>0.5</td><td class="n">1.20</td><td class="n">1.17</td><td class="n">1.07</td><td class="n">0.97</td><td class="n">0.79</td><td class="n">0.67</td><td class="n">1, 1.20</td></tr>
<tr><td>0.6</td><td class="n">1.28</td><td class="n">1.31</td><td class="n">1.24</td><td class="n">1.15</td><td class="n">0.97</td><td class="n">0.82</td><td class="n">2, 1.31</td></tr>
<tr><td>0.7</td><td class="n">1.36</td><td class="n">1.46</td><td class="n">1.45</td><td class="n">1.39</td><td class="n">1.22</td><td class="n">1.07</td><td class="n">2, 1.46</td></tr>
<tr><td>0.8</td><td class="n">1.44</td><td class="n">1.63</td><td class="n">1.69</td><td class="n">1.68</td><td class="n">1.58</td><td class="n">1.44</td><td class="n">3, 1.69</td></tr>
<tr><td>0.9</td><td class="n">1.52</td><td class="n">1.81</td><td class="n">1.97</td><td class="n">2.05</td><td class="n">2.09</td><td class="n">2.04</td><td class="n">6, 2.09</td></tr>
</tbody></table>

Check one cell by hand: α = 0.7, γ = 3, c = 0.25. The numerator is (1 − 0.7<sup>4</sup>) / 0.3 = (1 − 0.2401) / 0.3 ≈ 2.533 tokens. The denominator is 3 × 0.25 + 1 = 1.75 target steps. S ≈ 2.533 / 1.75 ≈ 1.45, as in the table.

To reproduce the tables yourself:

```python
def S(a, g, c):
    return (1 - a ** (g + 1)) / ((1 - a) * (g * c + 1))

for c in (0.05, 0.25):
    for a in (0.5, 0.6, 0.7, 0.8, 0.9):
        best = max(range(1, 61), key=lambda g: S(a, g, c))
        print(c, a, [round(S(a, g, c), 2) for g in (1, 2, 3, 4, 6, 8)], best, round(S(a, best, c), 2))
```

## Three lessons from the tables

**Draft cost is as important as draft quality.** At α = 0.7 a cheap head reaches 2.35 while an expensive draft peaks at 1.46. That single observation explains why the field moved from separate draft models to heads that reuse the target's hidden states (Lesson 5).

**A long draft with mediocre acceptance is worse than no speculation at all.** In the bottom-left of the second table S drops below 1: at α = 0.5 and γ = 8, the system decodes at two thirds of its normal speed.

**The optimal γ varies by a factor of five across plausible α.** And α itself varies by request and even by position within a request. A fixed γ is always a compromise. That is why engines offer early stopping when the draft's own confidence is low (llama.cpp's <code>--spec-draft-p-min</code>) and dynamic drafting. [Exercise 2](../ex02-optimal-draft-length/) finds the optimal γ analytically.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2211.17192">Fast Inference from Transformers via Speculative Decoding</a> (Leviathan, Kalman, Matias, ICML 2023): the acceptance rule, its proof and the speedup formula used throughout this week; read Sections 2 and 3.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/pdf/2401.07851">Unlocking Efficiency in Large Language Model Inference: A Comprehensive Survey of Speculative Decoding</a> (Xia et al., 2024): taxonomy of drafters and verifiers; use it as a map, then read the primaries.</li>
</ul>

The model says the two levers are α and c. The next lesson tours the learned drafts that engineers built to push α up and c down at the same time.
