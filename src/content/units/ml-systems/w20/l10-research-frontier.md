---
course: "ml-systems"
week: 20
kind: "lesson"
order: 10
title: "The research frontier of KV-cache management"
minutes: 7
summary: "Which parts of KV-cache management are settled, what did 2024 to 2026 work add, what is still contested, and which questions remain open?"
covers:
  - "What every major engine now does by default"
  - "Recent work: pooled stores, prefix-aware scheduling, hybrid models, production studies"
  - "The contested design choices and the open questions"
chapters:
  - { t: "0:00", title: "Settled: what every engine does" }
  - { t: "1:00", title: "Recent work, 2024 to 2026" }
  - { t: "3:30", title: "Contested: three design arguments" }
  - { t: "5:00", title: "Open: placement, fleets, non-prefix reuse, isolation" }
  - { t: "6:20", title: "From open problems to the lab" }
recap:
  - "Paged allocation, prefix caching with LRU-style eviction and CPU offload are standard in vLLM, SGLang and TensorRT-LLM, and KV connectors make external stores pluggable."
  - "Recent work made pooled KV stores practical, scheduled for prefix locality across GPUs, and showed that production reuse differs sharply between chat, API and agent traffic."
  - "Radix trees versus block hashes, pooled versus local caches, and how lossy a reuse cache may be are still argued."
  - "Cost-aware placement across tiers, fleet-level placement of work, non-prefix reuse and the interaction with tenant isolation and speculative decoding are open."
---

[Lessons 20.2 to 20.9](../l02-paged-kv-allocation/) built the single-node picture: allocate in blocks, share with copy-on-write, reuse prefixes, evict by value, spill to tiers that beat recomputation, and compress. This lesson sorts that material by how certain it is, and names where research is moving. It ends at the open problems on the week page.

## Settled

Four things are no longer in question.

1. **Paged allocation.** Every major engine (vLLM, SGLang, TensorRT-LLM) allocates KV in blocks or pages as tokens arrive.
2. **Prefix caching with LRU-style eviction.** Block-level (vLLM) or token-level (SGLang) prefix caches with tail-first or leaf-only LRU are on by default or one flag away.
3. **CPU offload and the break-even argument.** Keeping KV in host memory is standard, and the reasoning of [Lesson 20.8](../l08-fetch-or-recompute/) (fetch beats recompute when the tier is faster than KV bytes per token × R_prefill) is accepted.
4. **Pluggable stores.** KV connectors make external stores a configuration choice rather than a fork of the engine.

## Recent work, 2024 to 2026

- **Pooled KV stores.** Mooncake (FAST 2025) and LMCache (2025) made cluster-wide KV stores practical, with transfer engines fast enough to beat recomputation on large GPUs.
- **Prefix-aware scheduling across GPUs.** Preble (arXiv 2407.00023) distributes prompts across GPUs to keep shared prefixes together while still balancing load. Its premise is that pure prefix affinity overloads the replicas holding popular prefixes, so locality and balance must be traded explicitly.
- **Kernels for shared prefixes.** FlashInfer (MLSys 2025) provides cascade attention, the shared-prefix kernel from [Lesson 20.6](../l06-radix-trees-and-slots/), in a general attention engine.
- **Is paging in the kernel necessary?** vAttention (ASPLOS 2025) revisits the question by keeping KV virtually contiguous.
- **Hybrid models.** Marconi (MLSys 2025) studies prefix caching for models that mix attention with state-space layers. A state-space layer's state summarises the whole prefix and cannot be truncated at an arbitrary position, so the cache must choose which prefix states are worth saving at all.
- **Production characterisation.** Studies of KV reuse at large providers (for example Wang et al., USENIX ATC 2025) show that reuse patterns differ sharply between chat, API and agent traffic, and that simple LRU leaves hit rate on the table.

<div class="keyidea">The mechanisms of single-node KV management are settled; the frontier is about where KV should live across tiers and replicas, and about which work to place where so that it reuses what is already cached.</div>

## Contested

Three design arguments are still live.

1. **Radix tree or block hashes?** Token-granular radix trees match more precisely; block hashes keep metadata small and kernels efficient. Neither has shown a decisive end-to-end win across workloads.
2. **Pooled or local?** Mooncake's view is that KV should be pooled across a cluster and requests scheduled around it. The llm-d and Dynamo routers keep caches local to each replica and route requests to them. Pooling pays in network and complexity; locality pays in load imbalance.
3. **How lossy may a reuse cache be?** Quantisation, token dropping and blending all trade exactness for capacity. A cache whose purpose is exact reuse sits uneasily with lossy entries, and the field has no shared standard for validating them.

## Open

- **Cost-aware eviction and placement.** Policies that use the actual cost of each tier and the reuse probability of each prefix (the value formula of [Lesson 20.7](../l07-eviction-hit-rate-curves/)) instead of independent LRU per tier.
- **Fleet-level placement of work.** Placing requests, and especially offline or batch work, where caches will help, without evicting what online traffic needs.
- **Reuse beyond prefixes.** Reusing KV for content that is not at the start of a prompt, beyond what CacheBlend's partial recomputation achieves.
- **Interactions.** How prefix caching interacts with tenant isolation (the timing side channel of [Lesson 20.5](../l05-vllm-hashed-blocks/)) and with speculative decoding ([Week 21](../../w21/)), whose draft and target models each keep their own KV.

The first two of these are written up as research questions, with prior work and a first experiment, in the [open problems](../#open-problems) on the week page; the first is the core axis of the course's Direction B. Before tackling them, the lab gives you the tools: a one-pass hit-rate curve on a production trace, a policy simulator, and measurements on a real server.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2407.00023v1">Preble: Efficient Distributed Prompt Scheduling for LLM Serving</a> (Srivatsa et al., arXiv 2024): balancing prefix locality against load across GPUs; prior work for gap w20-1.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2407.00079">Mooncake: A KVCache-centric Disaggregated Architecture for LLM Serving</a> (Qin et al., arXiv 2024): the longer technical report with scheduling details.</li>
<li><span class="tag">Docs</span><a href="https://docs.nvidia.com/dynamo/latest/components/router/README.html">NVIDIA Dynamo KV router</a> (NVIDIA): routing requests by cached-prefix overlap and load, the fleet view previewed here.</li>
<li><span class="tag">Code</span><a href="https://github.com/llm-d/llm-d">llm-d</a> (llm-d project): Kubernetes-native distributed serving with prefix-cache-aware scheduling.</li>
</ul>
