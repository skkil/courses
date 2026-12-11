---
course: "ml-systems"
week: 19
kind: "lesson"
order: 9
title: "Three ceilings: sizing a server on paper"
minutes: 10
summary: "Before any experiment, how many requests per second can one GPU serve for a given workload, and which resource runs out first?"
covers:
  - "The compute, KV-memory and decode-bandwidth ceilings of a server"
  - "Using Little's law to turn latency into KV memory in use"
  - "Worked examples on the entry and cloud tiers"
  - "How long prompts flip the binding ceiling from compute to KV memory"
chapters:
  - { t: "0:00", title: "Capacity is the lowest of several ceilings" }
  - { t: "1:20", title: "Entry tier: the compute ceiling" }
  - { t: "3:40", title: "Entry tier: KV memory via Little's law, and decode" }
  - { t: "5:50", title: "Where goodput really lands" }
  - { t: "7:00", title: "Cloud tier, and how long prompts flip the answer" }
  - { t: "9:10", title: "Recap" }
recap:
  - "A server's capacity is the lowest of its ceilings: prefill compute, KV memory and decode bandwidth."
  - "In a busy server every token, prompt or output, costs about 1/R_prefill, so the compute ceiling is R_prefill divided by the total tokens per request."
  - "Little's law turns a latency into a number of requests in the system, and so into KV memory in use; the KV ceiling is reached when that fills the cache."
  - "Queueing makes goodput land well below the lowest ceiling, roughly half of it in our entry-tier simulation."
  - "With short prompts the H100 is balanced between compute and decode; with long prompts and long answers, KV memory becomes the binding ceiling."
---

[Lesson 19.8](../l08-goodput-and-queueing/) showed that latency explodes as a server nears its capacity limit. But what is that limit? A server has several resources, and its capacity is set by whichever saturates first. This lesson finds those **ceilings** on paper, with the step-time model of [Lesson 19.3](../l03-chunked-prefill/) and Little's law, before any experiment. Lab 19.3 then checks the prediction with a simulator.

## The workload and the three ceilings

**Workload.** Requests average 1,000 prompt tokens and 250 output tokens. The model is 8B with 128 KiB of KV per token ([Lesson 19.6](../l06-preemption-recompute-swap/) derived that number).

We check three ceilings:

1. **Prefill compute**: the GPU cannot process more tokens per second than R_prefill.
2. **KV memory**: the requests in the system cannot hold more KV than the cache has.
3. **Decode bandwidth**: decode steps must produce output tokens fast enough, within the TPOT target.

## Entry tier: the compute ceiling

**Inputs (all estimates).** 4.9 bits per weight (W ≈ 4.9 GB), BW = 272 GB/s, R_prefill ≈ 1,400 tokens/s, c = 2 ms. About 2 GB is left for KV after the weights and runtime buffers: 2 × 10⁹ B / 131,072 B ≈ 15,000 tokens, about 16,000 if the 2 GB is 2 GiB. We use 16,000.

**Prefill alone.** Each request needs 1,000 / 1,400 ≈ 0.71 s of prefill compute, so prefill alone would saturate the GPU at 1,400 / 1,000 = 1.4 requests/s.

**Every token counts at saturation.** It is tempting to say the 250 decode tokens ride free, as they do in a memory-bound decode step. But a saturated server always has prompts waiting, so its steps are full of prefill chunks and are **compute bound** (above N&#42;). In such a step a decode token costs 1/R_prefill like any other token. So the honest compute ceiling counts all tokens:

<div class="formula">λ_compute ≈ R_prefill / (prompt tokens + output tokens) = 1,400 / 1,250 ≈ 1.1 requests/s</div>

## Entry tier: KV memory and decode

**KV memory, via Little's law.** Take a moderate load of λ = 0.5 requests/s and assume TTFT ≈ 0.8 s and TPOT ≈ 22 ms.

1. Time in system: W ≈ 0.8 s + 250 × 0.022 s = 6.3 s.
2. Requests in system: L = λ × W = 0.5 × 6.3 ≈ 3.2.
3. A running request holds its prompt plus, on average, half its output: 1,000 + 125 = 1,125 tokens.
4. KV in use: 3.15 × 1,125 ≈ 3,500 tokens, about a fifth of the cache.
5. The cache fills at L = 16,000 / 1,125 ≈ 14.2 requests, which at this W means λ ≈ 14.2 / 6.3 ≈ 2.3 requests/s.

So KV is not the first limit: it would bind at about 2.3 requests/s, above the 1.1 compute ceiling.

**Decode bandwidth.** A pure decode step with 14 requests reads the weights plus their KV: 14 × 1,125 × 131,072 B ≈ 2.1 GB. Step time ≈ 2 ms + 18 ms × (1 + 2.1/4.9) ≈ 28 ms, so the batch produces about 14 / 0.028 ≈ 500 tokens/s. At 1.1 requests/s we need only 250 × 1.1 ≈ 280 output tokens/s. Decode does not bind.

**Conclusion.** Compute binds first, at about 1.1 requests/s.

## Where goodput really lands

The ceiling is a hard limit, not an operating point. As λ approaches 1.1, queueing inflates W ([Lesson 19.8](../l08-goodput-and-queueing/)). A larger W means more admitted requests holding KV, so the cache starts to fill and preemptions begin. The two ceilings collide, and goodput at 90 percent attainment lands well below 1.1.

How far below? We ran the simulator you build in [Lab 19.2](../lab02-build-scheduler-simulator/) on a synthetic Poisson trace of 800 requests with exactly these lengths, the entry-tier inputs above, a 128-token budget and SLOs of 2 s TTFT and 100 ms TPOT. Attainment was 0.94 at 0.55 requests/s, 0.896 at 0.6 and 0.52 at 0.8, and preemptions rose from a handful below 0.7 requests/s to dozens at 0.9. The simulation also showed TPOT nearer 33 ms than 22 ms at 0.5 requests/s, because decodes often share a step with a prefill chunk, so W ≈ 9.3 s and L ≈ 4.7, still far from the KV limit. Goodput is therefore about 0.55 to 0.6 requests/s, roughly half the compute ceiling (this is one simulated input; your numbers will differ).

<div class="keyidea">Find the ceilings first: compute (R_prefill over total tokens per request), KV (cache size over tokens per request, turned into a rate by Little's law) and decode. The lowest one is the hard limit, and goodput sits well below it because of queueing.</div>

## Cloud tier, and how long prompts flip the answer

**Inputs (H100, BF16, estimates).** W ≈ 16 GB, BW = 3.35 TB/s, R_prefill ≈ 30,000 tokens/s, c = 2 ms, about 60 GB for KV: 60 × 10⁹ / 131,072 ≈ 460,000 tokens.

1. **Compute.** Prefill alone saturates at 30,000 / 1,000 = 30 requests/s; counting all tokens, 30,000 / 1,250 = 24 requests/s.
2. **Decode.** A step at batch 64 reads 4.8 ms of weights plus 64 × 1,125 × 131,072 B ≈ 9.4 GB of KV (2.8 ms), plus c: about 9.6 ms. That is 64 / 0.0096 ≈ 6,700 tokens/s, or about 27 requests/s at 250 output tokens each.
3. **KV.** 460,000 tokens hold about 400 requests of 1,125 tokens; not a limit.

Compute and decode both sit in the 20s of requests/s: this server is balanced.

**Now change the traffic** to long documents or agent sessions: 16,000-token prompts and 1,000-token answers.

1. A request in the middle of its answer holds (16,000 + 500) × 131,072 B ≈ 2.2 GB, so the cache holds about 60 / 2.2 ≈ 28 requests.
2. Compute ceiling: 30,000 / 17,000 ≈ 1.8 requests/s.
3. Decode at batch 28 reads 4.8 ms of weights plus 28 × 2.2 GB of KV (about 17.9 ms at 3.35 TB/s), plus c: TPOT ≈ 25 ms. So W ≈ 0.5 s of prefill + 1,000 × 0.025 s ≈ 25 s.
4. At the compute ceiling, Little's law gives L ≈ 1.8 × 25 ≈ 44 requests, but only 28 fit. KV binds first, at about 28 / 25 ≈ 1.1 requests/s.

The same GPU and model flip from compute bound to memory bound when the workload changes. This is why the scheduler's admission rule matters most for long-context traffic, and why [Week 20](../../w20/) and [Week 22](../../w22/) spend so much effort on KV memory. [Lab 19.3](../lab03-simulate-policies/) checks the entry-tier prediction with the simulator, and [Lab 19.5](../lab05-vllm-priority-and-writeup/) with vLLM.

These ceilings come from settled models. The last lesson turns to what is not settled: the research frontier of engine scheduling.
