---
course: "ml-systems"
week: 21
kind: "lesson"
order: 2
title: "The acceptance rule and why it is exact"
minutes: 8
summary: "Which rule decides whether to keep a drafted token, and why does it reproduce the target's distribution exactly for any draft?"
covers:
  - "State the min(1, p/q) acceptance rule and the residual distribution"
  - "Prove that the emitted token is distributed exactly as the target's sample"
  - "Check the proof on a three-token example, by hand and by simulation"
  - "Explain why greedy verification reduces to an argmax match"
chapters:
  - { t: "0:00", title: "The question: can a bad guesser change the output?" }
  - { t: "1:00", title: "The acceptance rule and the residual" }
  - { t: "2:40", title: "The proof in three lines" }
  - { t: "4:30", title: "A three-token example, by hand and by simulation" }
  - { t: "6:20", title: "From one position to the whole sequence, and greedy decoding" }
  - { t: "7:20", title: "Recap" }
recap:
  - "A drafted token x is accepted with probability min(1, p(x)/q(x)), where p is the target's next-token distribution and q is the draft's."
  - "On rejection, the replacement is sampled from the residual max(0, p - q), normalised, and the rest of the round's drafts are discarded."
  - "The accepted mass sum of min(p, q) and the residual's normaliser are complementary, so the emitted token has probability exactly p(x) for any draft q."
  - "A terrible draft can only make the system slow, never wrong; by induction over positions the whole sequence has the target's distribution."
  - "Under greedy decoding the rule collapses to accepting a draft token if and only if it equals the target's argmax."
---

[Lesson 1](../l01-idle-compute-in-decode/) introduced the loop: a cheap draft guesses tokens, and the target checks them in one pass. That raises an obvious worry. If the draft is a much weaker model, could its guesses leak into the output and change what the target would have said? This lesson gives the rule that decides which guesses to keep and proves that the answer is no.

## The acceptance rule

Fix one position in the sequence. Two distributions over the vocabulary matter there:

- **p** is the target's next-token distribution, after temperature, top-p and every other sampling transform.
- **q** is the draft's next-token distribution at the same position.

The draft sampled a token x from q. The target, in its verification pass, computed p at the same position. We accept x with probability

<div class="formula">a(x) = min(1, p(x) / q(x))</div>

So if the target likes x at least as much as the draft did, we always keep it. If the draft over-proposed x, we keep it only part of the time.

If x is rejected, we sample a replacement from the residual distribution

<div class="formula">r(x) = max(0, p(x) − q(x)) / Σ<sub>y</sub> max(0, p(y) − q(y))</div>

and stop the round. The later draft tokens were conditioned on a token we did not keep, so they are discarded. The residual puts mass only where the target wanted more than the draft proposed. It fills exactly the gap that rejection left.

## The proof

We want the probability that the round emits token x at this position. There are two ways to emit x:

1. x was drafted and accepted.
2. Some draft token was rejected, and x was then sampled from the residual.

Write both terms down:

<div class="formula">P(x) = q(x)·min(1, p(x)/q(x)) + P(reject)·r(x) = min(p(x), q(x)) + P(reject)·r(x)</div>

The first term simplifies because q(x)·min(1, p(x)/q(x)) = min(q(x), p(x)).

Next we need P(reject). The probability of accepting, summed over everything the draft could propose, is Σ<sub>y</sub> min(p(y), q(y)). So

<div class="formula">P(reject) = 1 − Σ<sub>y</sub> min(p(y), q(y))</div>

Now look at the residual's normaliser. Since max(0, p − q) = p − min(p, q), it equals Σ<sub>y</sub> (p(y) − min(p(y), q(y))) = 1 − Σ<sub>y</sub> min(p(y), q(y)). That is the same number as P(reject). The two cancel, and P(reject)·r(x) is just p(x) − min(p(x), q(x)). Therefore

<div class="formula">P(x) = min(p(x), q(x)) + p(x) − min(p(x), q(x)) = p(x)</div>

The emitted token is distributed exactly as the target would have sampled it, whatever q is.

<div class="keyidea">The accept step keeps the overlap min(p, q) and the residual step supplies exactly the missing mass p − min(p, q), so the emitted token always follows p. A terrible draft only makes the system slow, never wrong.</div>

## A three-token example

Take a vocabulary of three tokens and these distributions at one position:

| Token | Target p | Draft q | Accept prob. min(1, p/q) | Overlap min(p, q) | max(0, p − q) |
|---|---|---|---|---|---|
| a | 0.6 | 0.3 | 1 | 0.3 | 0.3 |
| b | 0.3 | 0.3 | 1 | 0.3 | 0 |
| c | 0.1 | 0.4 | 0.25 | 0.1 | 0 |
| sum | 1.0 | 1.0 | | 0.7 | 0.3 |

Work through it step by step:

1. The round accepts with probability 0.7 (the overlap) and rejects with probability 0.3.
2. The residual is (0.3, 0, 0) / 0.3 = (1, 0, 0): after a rejection we always emit a.
3. Token a is emitted with probability 0.3 (accepted) + 0.3 × 1 (resampled) = 0.6.
4. Token b: 0.3 + 0 = 0.3. Token c: 0.1 + 0 = 0.1.

That is exactly p. Notice where the rejections come from: the draft over-proposes c (0.4 against 0.1), so three quarters of its c proposals are rejected and turned into a.

You can check this by simulation in a few lines of Python:

```python
import random
p = {"a": 0.6, "b": 0.3, "c": 0.1}   # target
q = {"a": 0.3, "b": 0.3, "c": 0.4}   # draft
res = {x: max(0.0, p[x] - q[x]) for x in p}
Z = sum(res.values())

def draw(d):
    u, acc = random.random(), 0.0
    for x, w in d.items():
        acc += w
        if u < acc: return x
    return x

def one_position():
    x = draw(q)                                   # draft proposes x ~ q
    if random.random() < min(1.0, p[x] / q[x]):   # accept with min(1, p/q)
        return x
    return draw({y: res[y] / Z for y in res})     # else resample from the residual

random.seed(0)
N = 200_000
counts = {x: 0 for x in p}
for _ in range(N): counts[one_position()] += 1
print({x: round(counts[x] / N, 3) for x in p})
```

With Python 3.13 and seed 0 this printed `{'a': 0.601, 'b': 0.298, 'c': 0.101}`: the target's distribution up to sampling noise. Change q to anything you like and the output stays at p; only the acceptance rate changes.

## From one position to the whole sequence

The proof covers one position. The whole sequence follows by induction over positions. Each later position is conditioned on an accepted prefix that is itself correctly distributed, so each emitted token has the target's conditional distribution given the true prefix. The joint distribution of the sequence is therefore the target's.

Under greedy decoding (temperature 0), p puts all its mass on the target's argmax. The rule collapses to "accept if and only if the draft token equals the target's argmax", and the replacement on rejection is that argmax. This is the form most engines use for temperature 0 requests.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2211.17192">Fast Inference from Transformers via Speculative Decoding</a> (Leviathan, Kalman, Matias, ICML 2023): the acceptance rule, its proof and the speedup formula used throughout this week; read Sections 2 and 3.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2302.01318">Accelerating Large Language Model Decoding with Speculative Sampling</a> (Chen et al., 2023): the independent DeepMind derivation, evaluated on a 70B model in a distributed setting.</li>
</ul>

The proof is exact on paper. The next lesson asks what "lossless" still promises once real kernels, sampling transforms and relaxed rules are involved, and what the overlap Σ min(p, q) tells us about speed.
