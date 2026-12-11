---
course: "ml-systems"
week: 21
kind: "lesson"
order: 10
title: "Long contexts, goodput control and who pays"
minutes: 9
summary: "Why can speculation still pay at large batch when contexts are long, and how should a server decide, from live signals, how much to speculate?"
covers:
  - "Show why per-request KV reads keep long-context decode memory-bound at any batch"
  - "Describe MagicDec's bounded-KV draft and TurboSpec's closed-loop control"
  - "Frame speculation length as a control variable with sensors, a target and a safe default"
  - "Weigh speculation's cost from the provider's side"
chapters:
  - { t: "0:00", title: "The hook: the knee model forgot the KV cache" }
  - { t: "1:00", title: "Long contexts keep decode memory-bound" }
  - { t: "3:40", title: "MagicDec: a draft with a bounded KV cache" }
  - { t: "4:40", title: "Goodput-driven control: TurboSpec and dynamic modes" }
  - { t: "6:00", title: "Speculation is optimistic concurrency, and the provider's bill" }
  - { t: "8:10", title: "Recap" }
recap:
  - "At long context each request's decode step reads its own KV cache, so memory traffic grows with the batch instead of being shared like the weights."
  - "For an 8B model at 32K tokens, each request adds about 1.44 ms of KV reads per step on the Cloud tier but only about 0.14 ms of verify compute for four tokens, so the step stays memory-bound at any batch that fits."
  - "MagicDec keeps the draft cheap at long context with a sparse, bounded KV cache and reports up to 2.51x speedup for Llama-3.1-8B at batch sizes 32 to 256."
  - "TurboSpec profiles the step-time function, estimates acceptance online and picks the speculation length that maximises goodput, treating speculation length as an actuator."
  - "At low load rejected tokens use compute that was idle anyway; at high load they displace billable tokens, so for a fleet speculation is a knob turned by load, not a feature flag."
---

[Lesson 9](../l09-speculation-under-batching/) concluded that speculation stops paying once the verify batch crosses the compute knee. That model counted only the weight reads. This lesson puts the KV cache back, finds a regime where speculation pays even at large batch, and then turns to the operator's real question: who decides, from which signals, how much to speculate?

## Long contexts keep decode memory-bound

MagicDec (Sadhukhan et al., ICLR 2025) points out that the knee model forgets the KV cache. At long context, each request's decode step reads its own KV, and that traffic grows with B rather than being shared like the weights.

Let us size it. Take an 8B model with grouped-query attention whose KV is about 144 KiB per token in BF16 ([Week 5](../../w05/)). That is the shape with 36 layers, 8 KV heads and 32 query heads of dimension 128.

1. **KV bytes per request.** At a 32K-token context (32,768 tokens): 32,768 × 144 KiB ≈ 4.8 GB per request per step. That is already almost a third of the 16 GB of BF16 weights.
2. **Memory time per request.** On the Cloud tier: 4.8 GB / 3.35 TB/s ≈ 1.44 ms of extra reads per request per step.
3. **Compute per verify token.** The weights give 16 GFLOP per token. Attention over 32K tokens adds about 4 × 36 layers × 32 heads × 128 × 32,768 ≈ 19 GFLOP. Together about 35 GFLOP, or about 0.036 ms at 990 TFLOPS.
4. **Compare per request.** Verifying γ + 1 = 4 tokens costs about 0.14 ms of compute, about ten times less than the request's 1.44 ms of KV reads.

Both the memory time and the compute time grow linearly with B, and memory grows about ten times faster. So the step stays memory-bound at any batch that fits, far past the "weight knee". In this estimate a request could verify about 40 tokens per step before its own compute caught up with its own KV reads.

One practical limit: an 80 GB GPU holds only about 13 such requests next to the 16 GB of weights, so large batches at long context need more memory, for example several GPUs. These are estimates that ignore kernel efficiency.

MagicDec's answer to the draft's side of the problem is a draft with a sparse, bounded KV cache, so the draft stays cheap even at long context. It reports up to 2.51x speedup for Llama-3.1-8B at batch sizes 32 to 256.

<div class="keyidea">Speculation pays wherever the step is memory-bound, and the weights are not the only bytes. At long context each request brings its own KV traffic, so the right question is not "is the batch large?" but "what is the actual bottleneck?"</div>

[Week 22](../../w22/) develops the long-context cost model in full.

## Goodput-driven control

If the right amount of speculation depends on load, context length and acceptance, then a fixed setting is wrong most of the time. TurboSpec (Liu et al., 2024, revised 2025) closes the loop:

1. Profile the engine's step-time function t(n).
2. Estimate acceptance online from recent rounds.
3. Predict goodput (accepted tokens per second) for each candidate speculation length.
4. Pick the best one at runtime, inside vLLM.

vLLM's documentation now also lists a dynamic speculative decoding mode for workloads with fluctuating load. The control-theory framing is the right one: speculation length is an actuator, measured acceptance and step time are sensors, and the objective is goodput subject to latency SLOs (service-level objectives, such as a p95 TPOT, time per output token, target).

<div class="lens"><h4>Speculation is optimistic concurrency, and it needs a governor</h4><p style="margin:0">Backend engineers have seen this pattern three times before: branch prediction in CPUs, optimistic concurrency control in databases (write first, validate at commit), and cache prefetching. All three buy latency with spare capacity and lose throughput when capacity is scarce, because the cost of a wrong guess is paid from the same resource as useful work. Good systems therefore throttle speculation from live signals: prefetchers back off when bandwidth is saturated, databases fall back to locking under contention. Treat speculation length in your engine exactly like the concurrency limit in the gateway of <a href="../../w08/">Week 8</a>: a control variable with sensors (accepted tokens per step, step time, queue depth), a target (goodput under the TPOT SLO), and a safe default of "off" when the sensors disagree. Export acceptance rate and accepted tokens per step as metrics (<a href="../../w10/">Week 10</a>); a sudden drop in acceptance after a model or prompt-template change is a real incident, because latency rises with no error anywhere.</p></div>

## Cost from the provider's side

Users pay per output token; providers pay per GPU-second. The two regimes look different on the bill:

| | Low load | High load |
|---|---|---|
| Compute spent on rejected tokens | was idle anyway | displaces billable tokens |
| Lower latency | meets a latency SLO with fewer replicas | gain shrinks or reverses (Lesson 9) |
| Draft weights and draft KV | spare memory | reduce the batch the target can hold |

For a fleet, speculation is a knob turned by load, not a feature flag.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2408.11049">MagicDec: Breaking the Latency-Throughput Tradeoff for Long Context Generation with Speculative Decoding</a> (Sadhukhan et al., ICLR 2025): the bottleneck-shift argument for speculation at large batch and long context.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2406.14066">TurboSpec: Closed-loop Speculation Control System for Optimizing LLM Serving Goodput</a> (Liu et al., 2024, revised 2025): goodput prediction and runtime control of speculation length in vLLM.</li>
</ul>

Speculation is one way to decode in parallel. The last lesson looks at other forms, from multi-token prediction to diffusion language models, and maps what is settled and what is open.
