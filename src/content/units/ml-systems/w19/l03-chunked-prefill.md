---
course: "ml-systems"
week: 19
kind: "lesson"
order: 3
title: "Chunked prefill and the step-time model"
minutes: 10
summary: "How many tokens should one engine step hold, and what does a long prompt cost everyone else when it shares a step with them?"
covers:
  - "Why one long prefill stalls every running decode"
  - "The step-time model t = c + max(W/BW, N/R_prefill) and its crossover N*"
  - "Choosing a chunk size on the entry and cloud tiers"
  - "How Sarathi-Serve and vLLM implement chunked prefill"
chapters:
  - { t: "0:00", title: "The stall: one prompt freezes every stream" }
  - { t: "1:20", title: "A model of one engine step" }
  - { t: "3:20", title: "The free-token crossover N*" }
  - { t: "4:40", title: "Worked example on the entry and cloud tiers" }
  - { t: "7:30", title: "What Sarathi-Serve and vLLM do" }
  - { t: "9:10", title: "Recap" }
recap:
  - "A step's time is about c + max(W/BW, N/R_prefill): reading the weights sets a floor, and above it every extra token costs 1/R_prefill."
  - "N* = R_prefill × W/BW is the number of tokens that ride free on a decode step; it is about 25 on the entry tier and about 140 on an H100 for an 8B model."
  - "Chunking a prompt below N* only adds steps and delays its first token; above N* every extra chunk token lengthens every other user's inter-token gap."
  - "Chunked prefill with a decode-first token budget (Sarathi-Serve's stall-free batching) is now the default in vLLM, where max_num_batched_tokens sets the budget."
---

[Lesson 19.2](../l02-continuous-batching/) turned a step into a flat list of tokens under a budget. Now suppose four users are streaming answers when a 3,000-token prompt arrives. If the engine processes that whole prompt in the next step, the four streams freeze until it is done. How long is the freeze, and how small should we cut the prompt to avoid it? To answer with numbers we need a model of how long one step takes.

## A model of one engine step

Prefill and decode stress the GPU differently. **Prefill** pushes many tokens through the same weights, so it is **compute bound**: its time grows with the number of tokens. **Decode** pushes one token per request, so it is **memory bound**: its time is set by reading the weights. In a mixed step, the GEMMs read each weight once and multiply it by every token in the step. Few tokens: reading weights dominates. Many tokens: arithmetic dominates.

A simple model that is good enough for design decisions:

<div class="formula">t_step ≈ c + max( W / BW , N_tokens / R_prefill )</div>

| Symbol | Meaning | Unit |
|---|---|---|
| W | weight bytes read per step | bytes |
| BW | memory bandwidth | bytes/s |
| R_prefill | prefill throughput of the GPU on this model | tokens/s |
| N_tokens | tokens in the step (decode tokens plus prefill chunk) | tokens |
| c | fixed overhead per step (kernel launches, sampling, scheduling) | s |

Attention's reads of the KV cache add a term proportional to the total context of the decoding requests. We leave it out here for clarity; the simulator in [Lab 19.2](../lab02-build-scheduler-simulator/) adds it back.

## The free-token crossover N&#42;

The two terms inside the max cross at

<div class="formula">N&#42; = R_prefill × W / BW</div>

Below N&#42; tokens, the step takes the same time no matter how many tokens it holds, because the compute units are idle while the weights stream in. So N&#42; is the number of prefill tokens that ride **for free** on a decode step. It is the ridge point of the roofline from [Week 3](../../w03/), expressed in tokens per step.

Above N&#42;, the step is compute bound and every extra token adds 1/R_prefill seconds, to everyone in the step.

<div class="keyidea">Chunk sizes below N&#42; waste free compute and only delay the prompt; chunk sizes above N&#42; buy the prompt a faster first token by lengthening every other user's inter-token gap. The right budget sits at or somewhat above N&#42;, capped by the TPOT target.</div>

## Worked example: choosing the chunk size on two tiers

**Inputs (entry tier).** An 8B model at 4.9 bits per weight, so W ≈ 4.9 GB, on an 8 GB GPU with BW = 272 GB/s. Prefill throughput is an estimate: each token costs about 2 × 8 × 10⁹ = 16 GFLOP, and we assume half of the tier's 45 TFLOPS, so R_prefill ≈ 22.5 × 10¹² / 16 × 10⁹ ≈ 1,400 tokens/s. Overhead c = 2 ms.

1. Weight streaming: W/BW = 4.9 GB / 272 GB/s ≈ 18 ms.
2. Crossover: N&#42; = 1,400 tokens/s × 0.018 s ≈ 25 tokens.
3. Scenario: four requests are decoding when a 3,000-token prompt arrives. Each step holds the 4 decode tokens plus a chunk of C prompt tokens, so step time = 2 ms + max(18 ms, (C + 4)/1,400).

| Chunk size C | Step time | Steps for the prompt | TTFT of the new request | Inter-token gap for the other four |
|---|---|---|---|---|
| no chunking | 2.15 s (once) | 1 | about 2.1 s | one 2.1 s stall |
| 512 | 371 ms | 6 | about 2.2 s | 371 ms |
| 128 | 96 ms | 24 | about 2.3 s | 96 ms |
| 32 | 28 ms | 94 | about 2.6 s | 28 ms |
| 16 | 20 ms | 188 | about 3.8 s | 20 ms |

Read the table from top to bottom. Without chunking, four users see their stream freeze for over two seconds. A 128-token chunk keeps their gaps under 100 ms while the new prompt's TTFT grows by only 0.2 s. Going to 16 tokens (below N&#42;) makes no step shorter than 20 ms, because the 18 ms weight read is a floor, but stretches the prompt over 188 steps and adds 1.7 s to its TTFT.

**Inputs (cloud tier).** The same model in BF16 on an H100 (W ≈ 16 GB, BW = 3.35 TB/s), with R_prefill ≈ 30,000 tokens/s (an estimate, about half of dense BF16 peak) and the same c = 2 ms.

1. W/BW = 16 GB / 3.35 TB/s ≈ 4.8 ms.
2. N&#42; = 30,000 × 0.0048 ≈ 140 tokens.
3. A 512-token chunk with 4 decodes: 2 ms + 516 / 30,000 s ≈ 19 ms per step. The 3,000-token prompt finishes in 6 steps, about 0.11 s, and the other users see 19 ms gaps.

The same policy question has very different answers. On the H100, chunking costs almost nothing in TTFT. On the entry tier, it is a real trade between one user's first token and the smoothness of everyone else's stream. [Exercise 19.2](../ex02-token-budget-from-tpot/) turns this into a rule: choose the largest budget whose step time still meets the TPOT target.

## What Sarathi-Serve and vLLM do

**Sarathi-Serve** (Agrawal et al., OSDI 2024) splits prefills into near-equal chunks and builds **stall-free** batches: every step contains all ongoing decodes plus a prefill chunk sized to a token budget derived from the TPOT target. The authors report up to 2.6× higher serving capacity than vLLM for Mistral-7B on one A100, and up to 5.6× for Falcon-180B with pipeline parallelism, under tail-latency constraints.

vLLM adopted the idea. Its scheduler configuration (`vllm/config/scheduler.py`) exposes:

- `enable_chunked_prefill`: on by default;
- `max_num_batched_tokens`: the per-step token budget;
- `max_num_seqs`: the cap on running requests;
- `long_prefill_token_threshold`: the most tokens one long prompt may take in a step (0 disables the cap), so that several prefills can make progress together.

The vLLM optimisation guide says the scheduler puts pending decodes into the step first and fills the remaining budget with prefill, and that smaller budgets favour inter-token latency while larger ones favour TTFT. That is exactly the trade in our table.

The deeper alternative is to stop mixing the phases. **Disaggregated serving** runs prefill and decode on different GPUs (DistServe, Splitwise, Mooncake), which removes the interference at the cost of moving the KV cache between machines. That is [Week 27](../../w27/).

The step-time model tells us what a step costs. The next lesson opens vLLM's source and follows one real step from the scheduler's decision to the sampled tokens.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2403.02310">Taming Throughput-Latency Tradeoff in LLM Inference with Sarathi-Serve</a> (Agrawal et al., OSDI 2024): chunked prefill and stall-free batches; start with the interference figures.</li>
<li><span class="tag">Start here</span><a href="https://github.com/vllm-project/vllm/blob/main/docs/configuration/optimization.md">vLLM: Optimization and Tuning</a> (vLLM docs): preemption by recompute, chunked prefill's decode-first policy and how to set the token budget.</li>
<li><span class="tag">Code</span><a href="https://github.com/vllm-project/vllm/blob/main/vllm/config/scheduler.py">vLLM SchedulerConfig</a> (vLLM): every scheduling knob with its default and docstring.</li>
</ul>
