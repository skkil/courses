---
course: "ml-systems"
week: 21
kind: "exercise"
order: 6
title: "Critique a speculative decoding paper's evaluation"
minutes: 8
summary: "A paper reports a 3.8x end-to-end speedup at batch 1, temperature 0, on MT-Bench, against an eager Python baseline: what is wrong with this evaluation, and which experiments would fix it?"
covers:
  - "Spot the evaluation choices that flatter speculative decoding"
  - "Specify the experiment that tests each weakness"
chapters:
  - { t: "0:00", title: "The question: a 3.8x headline" }
  - { t: "1:00", title: "Baseline strength and batch size" }
  - { t: "3:30", title: "Temperature and workload" }
  - { t: "5:30", title: "Hidden costs, and the model answer" }
---

## The problem

This exercise practises the whole week, especially [Lesson 3](../l03-lossless-in-practice/) (temperature), [Lesson 8](../l08-speculation-inside-the-engine/) (overheads), [Lesson 9](../l09-speculation-under-batching/) (batching) and the contested points of [Lesson 11](../l11-parallel-decoding-and-frontier/).

A paper reports a **3.8x end-to-end speedup** for a new draft method, measured:

| Setting | Value |
|---|---|
| Hardware | one A100 |
| Batch size | 1 |
| Temperature | 0 |
| Workload | MT-Bench |
| Baseline | an eager Python generate loop without CUDA graphs |

List four weaknesses of the evaluation and, for each, the experiment you would ask the authors for.

## Hints

<details class="qz"><summary>Hint 1</summary><p>For each row of the table, ask: does this choice make speculation look better than it would in a production engine under real traffic?</p></details>

<details class="qz"><summary>Hint 2</summary><p>Think about what a slow baseline step does to any method that reduces the number of steps, and where on the roofline batch 1 sits.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Lesson 3 showed how temperature changes acceptance; Lesson 6 showed that acceptance depends on whether the output copies the input. What costs of the draft are not visible in a latency number at all?</p></details>

## Worked solution

A model answer, as a numbered list of weaknesses with the experiment for each:

1. **Baseline strength.** An eager generate loop has large per-step overhead (Python, many kernel launches, no graphs). Any method that reduces the number of steps also removes that overhead, so the speedup is inflated. Ask for the baseline in vLLM or SGLang with CUDA graphs, and for the strongest existing speculation (EAGLE-3) in the same engine, so the new method is compared with the state of the art rather than with no speculation.

2. **Batch size.** Batch 1 is the regime where verification is free (Lesson 1): the decode step is deeply memory-bound and the arithmetic is idle. Production servers run many requests per step, where speculation competes with batching and can turn into a loss (Lesson 9). Ask for latency-throughput curves under an open-loop arrival process up to the engine's saturation point, or at least results at batch 8, 32 and 64.

3. **Temperature.** Temperature 0 maximises acceptance: the draft only has to match the argmax, and sampling noise never causes rejections (Lesson 3). Ask for results at temperature 0.7 and 1.0, which many chat deployments use.

4. **Workload.** MT-Bench is short and chat-like, and acceptance depends strongly on the task: copy-heavy work and free-form chat differ by a factor of several. Ask for code, summarisation, long-context and agentic traces, and for the distribution of accepted length per round, not only its mean.

5. **A fifth point: hidden costs.** Ask whether the draft's training cost and its memory are reported. Draft weights and draft KV reduce the maximum batch the target can hold, which matters exactly in the high-load regime the evaluation leaves out.

**Sanity check.** Each weakness should move the headline in the same direction, and they do: a stronger baseline lowers the ratio, larger batches lower it (Lesson 9's table falls from 2.20 to 0.70), higher temperature lowers acceptance, a broader workload lowers the average, and reporting memory exposes a cost that never appears in a batch-1 latency number. A result that survives all five is credible; a result shown only under these conditions describes the best case.

## Takeaway

Speculative decoding has a best case (batch 1, temperature 0, a weak baseline, a predictable workload) and many papers report only that. When you read or write an evaluation, demand a strong engine baseline, load curves, realistic temperatures, diverse workloads and full cost accounting.
