---
course: "ml-systems"
week: 23
kind: "lesson"
order: 7
title: "Co-serving online and offline LLM work"
minutes: 10
summary: "What can an LLM engine do that a generic GPU scheduler cannot when offline work must yield to online requests, and why is KV memory the harder half of the problem?"
covers:
  - "How ConServe, Echo, BlendServe, Valve, Aegaeon and Robion use engine knowledge"
  - "Why compute yields in microseconds but KV memory does not"
  - "Estimating swap and recompute costs for an offline batch on the Cloud tier"
chapters:
  - { t: "0:00", title: "The engine knows tokens, layers and KV blocks" }
  - { t: "1:00", title: "Online plus offline: ConServe, Echo, BlendServe" }
  - { t: "3:30", title: "Production and many models: Valve and Aegaeon" }
  - { t: "5:00", title: "Robots: Robion" }
  - { t: "5:50", title: "Memory is the harder half: a worked estimate" }
  - { t: "8:50", title: "Recap" }
recap:
  - "An LLM engine can yield offline work at layer boundaries, size offline batches to online latency targets and choose which KV blocks to keep, which a generic GPU scheduler cannot."
  - "Online/offline co-serving on one GPU is close to solved for compute: ConServe, Echo and Valve report large offline gains at small online cost, and Valve does it on 8,054 production GPUs."
  - "KV memory cannot be handed back quickly: it must be kept, swapped over PCIe, or dropped and recomputed."
  - "Swapping about 8 GB of KV over a PCIe Gen5 link takes roughly 170 ms, three orders of magnitude longer than compute preemption, so co-serving designs are judged as much by memory policy as by preemption latency."
---

[Lesson 23.6](../l06-preemption-from-outside/) showed that a scheduler outside the GPU can add priority by controlling what is submitted. An LLM engine can do better, because it knows more than a generic GPU scheduler: tokens, layers, batch composition and KV blocks (the key-value cache of each request). This lesson surveys the systems that use that knowledge, then shows with numbers why memory, not compute, is the hard part.

## Online plus offline: ConServe, Echo, BlendServe

Three systems from 2024 to 2025 define the design space for one GPU shared by online (interactive) and offline (batch) requests.

- **ConServe** (2024) harvests millisecond-scale idle cycles. A latency-aware token-level scheduler sizes offline batches to fit within online latency targets. Offline work yields at layer boundaries inside an iteration when online load spikes. Incremental KV checkpointing makes preempting and resuming offline requests nearly free. It reports on average 2.2x higher throughput and 2.9x lower online tail latency than state-of-the-art baselines on Llama-3.1 and Qwen-2.5 models.
- **Echo** (2025) argues that preemption-based approaches waste offline progress through KV recomputation. It prioritises KV blocks by task type and prefix-sharing potential, and uses predictors of execution time and memory to choose schedules. It reports up to 3.3x higher offline throughput while meeting online SLOs.
- **BlendServe** (2024) optimises offline batches alone. It reorders requests to overlap compute-heavy and memory-heavy work while keeping prefix sharing, reaching up to 1.44x over vLLM and SGLang. It shows how much an offline-only scheduler gains from latency tolerance, a gain co-serving should not throw away.

## Production and many models: Valve and Aegaeon

**Valve** (2026) is the production answer. It uses sub-millisecond compute preemption at most once per online request and rate-limited GPU memory reclamation at sub-layer granularity. It was deployed with a one-line driver change and a 20-line framework patch. On 8,054 production GPUs it raised cluster utilisation by 34.6%, which the authors equate to about 2,170 GPUs, with online TTFT up by under 5% and TPOT by under 2% ([Lesson 23.1](../l01-why-share-a-gpu/)).

**Aegaeon** (SOSP 2025) attacks the many-models problem rather than online plus offline. It auto-scales at token granularity, so a GPU can switch between models between decode steps. It cuts auto-scaling overhead by 97%, serves up to seven models per GPU, and delivers 1.5x to 9x more goodput than prior multi-model systems.

## Robots: Robion

**Robion** (2026 preprint) brings co-location to VLA (vision-language-action) serving for robot fleets. It runs a VLA's vision-language stage and its action-diffusion stage on two streams of one GPU, with a dynamic SM cap on the first. It co-locates several models with least-remaining-slack ordering. It reports up to 64 robots across 8 models on a 4-GPU server at 98% SLO attainment. [Lesson 23.9](../l09-delay-tolerance-direction-a/) checks that density against a back-of-envelope model.

## Memory is the harder half: a worked estimate

Compute can be handed back in microseconds to milliseconds. KV memory cannot. When an online burst needs memory that offline requests hold, there are only three options:

1. **Keep** the offline KV, which occupies memory the burst needs.
2. **Swap** it to host memory, which costs PCIe time ([Week 14](../../w14/)).
3. **Drop** it and recompute later, which costs wasted FLOPs.

To see the scale, take inputs on the Cloud tier (H100 SXM). These are estimates, not measurements:

- Model: a Llama-3-8B-shaped model (32 layers, 8 KV heads of dimension 128) with FP16 KV.
- Offline batch: 32 requests with 2,000 tokens of context each.
- PCIe Gen5 x16 at about 50 GB/s effective (an assumption; about 64 GB/s is the raw link rate).
- About 600 TFLOPS effective for prefill (an assumption, roughly 60% of the dense BF16 peak).

Now the steps:

1. **KV per token.** 32 layers × 8 heads × 128 × 2 (K and V) × 2 bytes = 131,072 bytes = 128 KiB.
2. **KV for the batch.** 32 × 2,000 = 64,000 tokens, so 64,000 × 128 KiB ≈ 8.4 GB (7.8 GiB).
3. **Swap time.** 8.4 GB / 50 GB/s ≈ 0.17 s = 170 ms, one way.
4. **Recompute cost.** About 2 × 8 × 10<sup>9</sup> = 16 GFLOP per token for the weights alone, so 64,000 × 16 GFLOP ≈ 1.0 PFLOP, or about 1.7 s at 600 TFLOPS (more with attention).

Compare these with compute preemption, which the previous lessons put at 0.1 to 1 ms. Freeing memory is two to three orders of magnitude slower. If an online burst needs that memory within a TTFT target of a few hundred milliseconds, the swap alone eats most of the budget.

This is why ConServe checkpoints KV incrementally (so little remains to copy at preemption time), why Echo makes KV priority depend on reuse (so the blocks kept are the valuable ones), and why Valve reclaims memory gradually and at fine granularity (so no single burst triggers a large copy).

<div class="keyidea">Compute yields in microseconds; KV memory yields in hundreds of milliseconds. Co-serving designs are judged as much by their memory policy as by their preemption latency.</div>

The [Research tab](../../research/) classifies single-GPU online/offline co-serving for LLMs as close to solved, and the sharing of GPUs with deadline jobs whose tolerance varies as open. The open problem "Reclaiming KV memory within a deadline" on the [week page](../#open-problems) asks for the missing model of how much memory to reserve. Before we can address the deadline side, we need the theory that real-time systems have used for fifty years.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2410.01228">ConServe</a> (2024 preprint): token-level scheduling, layer-wise preemption and incremental KV checkpoints.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2504.03651">Echo</a> (2025 preprint): KV priorities by task type and prefix sharing, and predictive scheduling.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2604.07874">Valve</a> (2026): production online/offline co-location on 8,054 GPUs with sub-millisecond compute preemption and rate-limited memory reclamation.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2609.12075">Robion</a> (2026 preprint): intra-GPU stage disaggregation and slack-ordered co-location for VLA serving.</li>
</ul>
