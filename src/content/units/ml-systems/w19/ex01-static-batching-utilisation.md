---
course: "ml-systems"
week: 19
kind: "exercise"
order: 1
title: "Expected utilisation of static batching"
minutes: 8
summary: "If output lengths are random, what fraction of a static batch's slots does useful work, and what does that mean for throughput compared with continuous batching?"
covers:
  - "The expected maximum of exponential lengths and the harmonic number"
  - "Slot utilisation of static batching for B = 1, 4 and 16"
chapters:
  - { t: "0:00", title: "The question: how much of a static batch is wasted" }
  - { t: "1:00", title: "Utilisation as mean over expected maximum" }
  - { t: "2:30", title: "The maximum of exponentials, one finish at a time" }
  - { t: "5:00", title: "Numbers for B = 1, 4, 16 and a simulation check" }
  - { t: "6:40", title: "What it means for continuous batching" }
---

## The problem

Output lengths in a batch are independent and **exponentially distributed** with mean m = 200 tokens. With static batching of B requests ([Lesson 19.2](../l02-continuous-batching/)), the batch runs until its longest answer finishes, and every slot is held until then.

Produce:

1. a formula for the expected **slot utilisation** (useful slot-steps divided by slot-steps held) as a function of B;
2. its value for B = 1, 4 and 16;
3. one paragraph on what it implies for throughput relative to continuous batching.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Utilisation is the expected total useful work, B × m, divided by the expected slot-steps held, B × E[max of the B lengths]. So everything depends on the expected maximum.</p></details>
<details class="qz"><summary>Hint 2</summary><p>Use the memoryless property of the exponential. While k requests are still running, the time until the next one finishes is exponential with mean m/k.</p></details>
<details class="qz"><summary>Hint 3</summary><p>Adding the waits for B, B−1, ..., 1 running requests gives m × (1/B + 1/(B−1) + ... + 1) = m × H_B, where H_B is the B-th harmonic number.</p></details>

## Worked solution

1. **Write utilisation in terms of the maximum.** The batch holds B slots for max(L_1, ..., L_B) steps. Useful work is L_1 + ... + L_B. Taking expectations of numerator and denominator:

   <div class="formula">U(B) = B × m / (B × E[max L_i]) = m / E[max L_i]</div>

2. **Find the expected maximum.** All B requests start together. With k requests still running, each finishes at rate 1/m, so the first of them finishes after an exponential time with mean m/k; by the memoryless property, the others start fresh at that moment. The batch therefore lasts m/B + m/(B−1) + ... + m/1 on average:

   <div class="formula">E[max L_i] = m × H_B, where H_B = 1 + 1/2 + ... + 1/B</div>

3. **Combine.** U(B) = m / (m × H_B) = **1 / H_B**. The mean m cancels: utilisation depends only on the batch size and the shape of the distribution.

4. **Compute the values.**

   | B | H_B | E[max] for m = 200 | Utilisation 1/H_B |
   |---|---|---|---|
   | 1 | 1.000 | 200 tokens | **1.00** |
   | 4 | 2.083 | 417 tokens | **0.48** |
   | 16 | 3.381 | 676 tokens | **0.30** |

5. **Interpret for throughput.** Continuous batching refills a slot as soon as its request finishes, so at saturation (work always waiting) every slot is busy every step: utilisation close to 1. With the same number of slots, continuous batching therefore delivers up to 1/0.30 ≈ **3.4 times** the throughput of static batching at B = 16, and about 2.1 times at B = 4. That is before counting the latency benefit: a short request is returned as soon as it finishes instead of waiting about 676 steps for the batch.

**Sanity check.** Two limits behave correctly: B = 1 gives utilisation 1 (nobody waits for anybody), and as B grows, H_B grows like ln B, so utilisation falls slowly towards 0. A Monte Carlo simulation in Python with 200,000 batches per size (numpy, exponential lengths with mean 200) gave 1.000, 0.479 and 0.296 for B = 1, 4 and 16, and mean maxima of 200, 417 and 676 tokens, matching the formula. Real output-length distributions are heavier tailed than exponential, so their maximum is larger and static batching wastes even more.

## Takeaway

When job sizes vary, anything that holds a group of jobs until the slowest finishes wastes capacity that grows with the group size. Release resources per job, at the finest granularity you can: for LLMs, at every iteration.
