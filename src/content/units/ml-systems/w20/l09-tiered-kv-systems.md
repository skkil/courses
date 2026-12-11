---
course: "ml-systems"
week: 20
kind: "lesson"
order: 9
title: "Tiered KV systems and KV compression"
minutes: 9
summary: "How do vLLM's KV connectors, LMCache, Mooncake and their relatives build KV tiers beyond GPU memory, and what does each kind of KV compression trade?"
covers:
  - "vLLM's KV connector interface and CPU offload"
  - "LMCache, Mooncake, CachedAttention, Dynamo and llm-d: what each adds"
  - "Quantised, architectural, token-dropping and transport compression, and their risks"
chapters:
  - { t: "0:00", title: "From a break-even number to real systems" }
  - { t: "1:00", title: "vLLM: offload and the KV connector" }
  - { t: "2:30", title: "LMCache and Mooncake: KV stores outside the engine" }
  - { t: "4:30", title: "Conversation caches and KV-aware routing" }
  - { t: "5:40", title: "Four kinds of KV compression" }
  - { t: "8:00", title: "Recap" }
recap:
  - "vLLM supports CPU offload of KV and a KV connector interface through which the scheduler asks an external store how many tokens of a waiting request it can supply."
  - "LMCache is an engine-independent KV layer over CPU DRAM, disk and remote back ends, shared across instances and engines."
  - "Mooncake pools a cluster's under-used CPU DRAM and SSD into a disaggregated KV store and schedules requests around where KV lives."
  - "Quantised KV and architectural changes shrink bytes per token safely; token dropping saves more but breaks exact reuse; transport codecs trade compute for network bandwidth."
---

[Lesson 20.8](../l08-fetch-or-recompute/) derived when a slower tier pays: when it delivers KV faster than KV bytes per token × R_prefill. This lesson looks at the systems that build such tiers in practice, then at compression, which shrinks the bytes per token and so improves every number at once.

## vLLM: offload and the KV connector

vLLM has two levels of support.

- **CPU offloading** keeps evicted KV in host DRAM so that a later hit fetches it over PCIe instead of recomputing.
- A general **KV connector** interface (`vllm/distributed/kv_transfer/kv_connector/v1`, imported by the scheduler) lets external stores plug in.

The connector changes one step of the scheduling loop. For each waiting request the scheduler already asks the local prefix cache how many leading tokens it holds ([Lesson 20.5](../l05-vllm-hashed-blocks/)). With a connector it also asks the connector how many further tokens the external store can supply. The request is then admitted with both kinds of hit, the external part is loaded, and only the remainder is prefilled.

Disaggregated prefill ([Week 27](../../w27/)), where one GPU prefills and another decodes, uses the same interface to move KV between them.

## KV stores outside the engine

**LMCache** (arXiv 2510.09665) is a KV layer that lives outside the engine.

1. It stores KV chunks in CPU DRAM, local disk and remote back ends (for example Redis, Mooncake Store and S3-compatible storage).
2. It shares them across engine instances and across engines (vLLM and SGLang), so one replica's prefill can serve another's hit.
3. It pipelines transfers with compute, using the layer-by-layer overlap from Lesson 20.8.

**Mooncake** (Qin et al., FAST 2025) is the serving platform behind Kimi, and its architecture is KV-centric. Its observation is that GPU servers in a cluster have large amounts of CPU DRAM and SSD that sit mostly idle. Mooncake pools them into a disaggregated KV store, connected by a high-bandwidth transfer engine, and its scheduler places requests around where their KV already lives. The paper reports up to 525 percent more throughput in some simulated scenarios and 75 percent more requests handled under real workloads.

Its store and transfer engine are open source, its public traces feed this week's lab, and SGLang's hierarchical cache (HiCache) can use it as a back end.

**CachedAttention** (Gao et al., USENIX ATC 2024) targets the largest source of reuse, multi-turn chat. It keeps a conversation's KV in host memory and disk between turns, and prefetches it toward the GPU, driven by the conversation scheduler, before the next turn needs it.

**NVIDIA Dynamo** and **llm-d** add the fleet view: KV-aware routing across replicas (send a request to the replica where its prefix lives) and tiered block managers. Routing is [Week 28](../../w28/)'s topic; the open problems on this week's page ask how far it can go.

| System | Where KV lives | What it adds |
|---|---|---|
| vLLM offload and connectors | host DRAM, or any plugged-in store | a standard hook in the scheduler |
| LMCache | DRAM, disk, remote back ends | sharing across instances and engines |
| Mooncake | pooled cluster DRAM and SSD | KV-centric scheduling, transfer engine |
| CachedAttention | host DRAM and disk | conversation-aware prefetching |
| Dynamo, llm-d | per replica, tiered | routing requests to their cached prefix |

<div class="keyidea">Tiered KV systems turn the break-even argument into infrastructure: a hook in the scheduler that asks an external store for hits, a store that pools memory nobody else uses, and a router that sends each request to where its KV already is.</div>

## Four kinds of compression

Compression reduces bytes per token, which multiplies every number in this week: concurrency, cache capacity, and the bandwidth a tier needs to beat recomputation. The options differ in what they risk.

1. **Quantised KV.** FP8 KV (`--kv-cache-dtype fp8` in vLLM) halves the bytes with small quality loss for most models. KIVI (ICML 2024) shows 2-bit KV, quantising keys per channel and values per token, because keys have outlier channels and values do not. Cost: dequantisation inside the attention kernel, and accuracy that must be validated per model.
2. **Architectural.** Grouped-query attention and multi-head latent attention ([Week 5](../../w05/)) cut KV at training time. There is nothing to tune at serving time, but they change every break-even bandwidth.
3. **Dropping tokens.** H2O, StreamingLLM and SnapKV keep only the KV entries judged important and discard the rest. They save memory at a quality risk, and they break exact prefix reuse, because a pruned prefix no longer equals the full one. [Week 22](../../w22/) covers them.
4. **Compressing for transport.** CacheGen (SIGCOMM 2024) encodes KV into a compact bitstream for network transfer, trading decode compute for bandwidth. CacheBlend (EuroSys 2025) attacks a different limit: it reuses the KV of RAG chunks that are **not** at the start of the prompt, recomputing a small fraction of tokens to repair the cross-attention between chunks. That addresses the chunk-ordering problem from [Lesson 20.4](../l04-prefix-caching-basics/).

| Kind | Example | Bytes saved | Main risk |
|---|---|---|---|
| Quantised | FP8, KIVI 2-bit | 2 to about 8 times | accuracy, kernel cost |
| Architectural | GQA, MLA | set at training | none at serving time |
| Token dropping | H2O, StreamingLLM, SnapKV | large, variable | quality, breaks exact reuse |
| Transport codec | CacheGen, CacheBlend | on the wire | decode compute, partial recompute |

A cache exists to reuse work exactly, so the safe options (quantisation validated on your model, architecture) combine well with prefix caching, while the lossy ones need their own evaluation. The last lesson asks what is settled, what is contested and what is still open in all of this.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://usenix.org/conference/fast25/presentation/qin">Mooncake: Trading More Storage for Less Computation</a> (Qin et al., FAST 2025): a KV-centric architecture that pools cluster DRAM and SSD; the source of the lab's trace.</li>
<li><span class="tag">Code</span><a href="https://github.com/LMCache/LMCache">LMCache</a> (LMCache team): storage back ends and the vLLM and SGLang integrations.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2402.02750">KIVI: A Tuning-Free Asymmetric 2bit Quantization for KV Cache</a> (Liu et al., ICML 2024): per-channel key and per-token value quantisation, the reference for aggressive KV compression.</li>
<li><span class="tag">Paper</span><b>CacheGen: KV Cache Compression and Streaming for Fast Large Language Model Serving</b> (Liu et al., SIGCOMM 2024): encoding KV for network transfer.</li>
</ul>
