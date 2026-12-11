---
course: "ml-systems"
week: 20
kind: "lesson"
order: 6
title: "Radix trees, slots and shared-prefix kernels"
minutes: 9
summary: "How do SGLang's radix tree and llama.cpp's slots implement prefix caching differently from vLLM, and why does a cached prefix still cost bandwidth at every decode step?"
covers:
  - "SGLang's RadixAttention: token-granular matching, leaf-only LRU, cache-aware scheduling"
  - "llama.cpp's per-slot prompt cache and host-memory prompt cache"
  - "Why shared-prefix attention kernels read a common prefix once per batch"
chapters:
  - { t: "0:00", title: "Same problem, a different data structure" }
  - { t: "1:00", title: "The radix tree: insert, match, split" }
  - { t: "3:20", title: "Leaf eviction and cache-aware scheduling" }
  - { t: "4:50", title: "llama.cpp: slots and the host prompt cache" }
  - { t: "6:20", title: "Reading a shared prefix 64 times per step" }
  - { t: "8:00", title: "Recap" }
recap:
  - "SGLang stores cached KV in a radix tree whose edges hold token sequences, so the longest cached prefix is one tree walk and matching is token granular with the default page size of one."
  - "SGLang evicts unreferenced leaves in LRU order, which removes private suffixes before shared roots, like vLLM's tail-first rule."
  - "SGLang's longest-prefix-match scheduling runs waiting requests with the longest cached prefix first, so related requests run while their prefix is resident."
  - "llama-server reuses the longest common prefix with a slot's last prompt and can keep further prompt states in a host-memory cache sized by --cache-ram."
  - "Caching saves prefill but not decode reads; shared-prefix kernels compute attention over a common prefix once for the whole batch."
---

[Lesson 20.5](../l05-vllm-hashed-blocks/) followed vLLM's chained block hashes. SGLang and llama.cpp answer the same question (what is the longest cached prefix of this prompt?) with different structures, and the differences matter for how precisely they match and how they schedule. The lesson ends with a cost that prefix caching does not remove at all.

## SGLang: the radix tree

SGLang's **RadixAttention** (Zheng et al., NeurIPS 2024) stores cached KV in a **radix tree**, a trie whose edges are labelled with token sequences rather than single tokens. Each edge also holds the KV for its tokens. Common prefixes share a path from the root.

Three operations do all the work.

1. **Match.** Walk from the root, following the edge whose label matches the next tokens of the prompt. The depth reached is the longest cached prefix, found in one walk.
2. **Insert.** After prefill, add the prompt's remaining tokens as a new edge under the node where matching stopped.
3. **Split.** If the prompt diverges in the middle of an edge, split that edge in two at the divergence point; the first half becomes shared, and the new suffix hangs off the split node.

For example, after "SYS Q1" is cached, the tree is one edge. When "SYS Q2" arrives, matching stops inside the edge after "SYS"; the edge splits into "SYS" with two children, "Q1" and "Q2". Both requests now share the "SYS" node's KV.

With the default **page size of one token**, matching is **token granular**: a prompt that shares 1,000 tokens reuses all 1,000, not the 992 that 16-token full blocks allow. The price is more metadata per token and less regular memory access for the kernel.

**Eviction** removes unreferenced **leaves** in LRU order. A leaf is always the most specific suffix of some prompt, so, like vLLM's tail-first rule, private suffixes go before the shared roots above them. The tree lives in `python/sglang/srt/mem_cache/` (`radix_cache.py`, with a hierarchical variant for host-memory tiers that [Lesson 20.9](../l09-tiered-kv-systems/) returns to).

## Cache-aware scheduling

A cache helps only if related requests run while their prefix is still resident. SGLang couples the tree with **cache-aware scheduling**: the LPM (longest prefix match) policy orders waiting requests by the length of their cached prefix, longest first. Requests that share a document then run close together, instead of being interleaved with unrelated ones that evict the document between them ([Week 19](../../w19/) covered the scheduling side and its fairness risk). The paper reports up to 6.4 times higher throughput than prior systems on workloads with shared structure, combining RadixAttention with SGLang's other optimisations.

| | vLLM | SGLang |
|---|---|---|
| Structure | hash map of chained block hashes | radix tree of token sequences |
| Match granularity | full blocks (16 tokens by default) | tokens (page size 1 by default) |
| Eviction | LRU free queue, request freed tail first | LRU over unreferenced leaves |
| Scheduling | prefix lookup per waiting request | plus longest-prefix-match ordering |

## llama.cpp: slots

`llama-server` works per **slot**, a fixed context that serves one request at a time (`-np` sets the number of slots). Each slot keeps the KV of its last prompt.

1. A request arrives. With `cache_prompt` on (the default), the server compares the prompt with the slot's previous prompt.
2. With several slots, `--slot-prompt-similarity` sets how much a prompt must match a slot's prompt for the server to pick that slot (default 0.10 in the current README; 0 disables the check).
3. The longest common prefix is reused; only the suffix is evaluated.
4. If a prompt cache in host memory is enabled, the server can also restore a better-matching saved prompt state from it. `--cache-ram` sets its size in MiB (the current README gives a default of 8,192, and 0 disables it).

Each response reports what happened: `tokens_cached` (prompt tokens reused) and `tokens_evaluated` (prompt tokens in total), and a `timings` object with `cache_n`, `prompt_n` (tokens actually processed) and `prompt_ms`. This is coarse compared with vLLM and SGLang: whole prompt states, not shared blocks. But it is the cache that CPU and Apple Silicon students can measure, and the lab does exactly that.

<div class="keyidea">Hash maps and radix trees both find the longest cached prefix and both evict private suffixes before shared roots; they differ in granularity, metadata cost and how tightly the cache is coupled to the scheduler.</div>

## Caching saves prefill, not decode reads

Prefix caching avoids **recomputing** a shared prefix. It does not stop every request in a batch from **reading** that prefix's KV separately at every decode step. A standard paged decode kernel processes each request independently, so it fetches the shared blocks once per request.

**Worked example.** Inputs: 64 requests in a decode batch share a 2,000-token system prompt; an 8B model with 128 KiB of KV per token; an H100 at 3.35 TB/s.

- Shared prefix KV: 2,000 × 128 KiB = 250 MiB, stored once thanks to caching.
- Read per decode step by a per-request kernel: 64 × 250 MiB = 15.6 GiB, about **5.0 ms** at 3.35 TB/s (some reads may hit the GPU's L2 cache, but 250 MiB is far larger than L2).
- Read once for the whole batch: 250 MiB, about **0.08 ms**.

**Shared-prefix attention kernels** (Hydragen, FlashInfer's cascade attention, ChunkAttention) take the second route. They compute attention over the shared part once for all queries in the batch, as one batched matrix multiply, and merge the result with each request's attention over its private suffix using the softmax-merge identity from FlashAttention (partial results combine exactly if each carries its maximum and normaliser). The KV read for the prefix drops by up to the batch size, 64 times here. That matters when decode is bandwidth bound on KV rather than on weights: long shared contexts and large batches.

So far every cache has had room. The next lesson asks what to throw away when it does not, and how to tell how much cache a workload actually needs.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2312.07104">SGLang: Efficient Execution of Structured Language Model Programs</a> (Zheng et al., NeurIPS 2024): RadixAttention and cache-aware scheduling.</li>
<li><span class="tag">Code</span><a href="https://github.com/sgl-project/sglang">SGLang</a> (SGLang team): read python/sglang/srt/mem_cache/radix_cache.py next to the scheduler's cache-aware policy.</li>
<li><span class="tag">Docs</span><a href="https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md">llama.cpp server README</a> (ggml-org): <code>cache_prompt</code>, <code>--cache-ram</code>, <code>--slot-prompt-similarity</code> and <code>tokens_cached</code>.</li>
<li><span class="tag">Paper</span><b>Hydragen: High-Throughput LLM Inference with Shared Prefixes</b> (Juravsky et al., arXiv 2024): attention decomposition that reads a shared prefix once per batch.</li>
</ul>
