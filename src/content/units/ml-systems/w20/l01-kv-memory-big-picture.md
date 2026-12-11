---
course: "ml-systems"
week: 20
kind: "lesson"
order: 1
title: "Why KV-cache memory management decides serving cost"
minutes: 7
summary: "Why does the way an engine allocates and reuses KV-cache memory change both how many requests fit on a GPU and how fast each one starts?"
covers:
  - "Why the same KV budget can hold two requests or twelve"
  - "Why a KV-cache miss costs GPU time, not a network round trip"
  - "How operating-system ideas map onto KV-cache management"
  - "The route the week takes, from allocation to fleet-wide reuse"
chapters:
  - { t: "0:00", title: "Two requests or twelve in the same 2 GiB" }
  - { t: "1:40", title: "A prompt that starts in 43 ms instead of 2 seconds" }
  - { t: "3:00", title: "An old problem: the operating-system view" }
  - { t: "4:40", title: "The new cost model: misses cost GPU seconds" }
  - { t: "5:40", title: "Map of the week" }
recap:
  - "On the entry tier an 8B model leaves about 2 GiB for KV, which is 16,384 tokens at 128 KiB per token."
  - "Reserving the maximum length per request admits only 2 requests in that space; allocating as tokens arrive admits about 12 at a 1,300-token average."
  - "A prompt whose KV is still cached skips most of its prefill, so time to first token can drop by a factor of 20 to 50."
  - "Almost every KV-management idea comes from operating systems; what is new is that a cache miss costs GPU recomputation."
---

[Week 5](../../w05/) showed that the KV cache (the stored keys and values of every past token, kept so that decoding does not recompute them) decides how many requests a server can hold. [Week 19](../../w19/) showed that this KV budget caps goodput on small GPUs. This week asks how to manage that memory well. We start with two numbers that show why management, not just capacity, is the lever.

## Two requests or twelve in the same memory

Take an 8B model quantised to 4.9 bits per weight on the **entry tier** (an 8 GB consumer GPU). The weights take 8 × 10⁹ × 4.9 / 8 bytes, about 4.9 GB. After the runtime's own buffers, about 2 GiB remain for KV. A Llama-style 8B model stores 128 KiB of KV per token (32 layers, 8 KV heads, head size 128, keys and values, 2 bytes each), so 2 GiB holds 2 × 2³⁰ / 131,072 = **16,384 tokens**.

How many requests is that? It depends entirely on the allocator.

| Allocation strategy | Space charged per request | Requests that fit |
|---|---|---|
| Reserve the maximum length (8,192 tokens) up front | 8,192 tokens | 16,384 / 8,192 = **2** |
| Allocate in 16-token blocks as tokens arrive (average request 1,300 tokens) | about 1,300 + 7.5 tokens | 16,384 / 1,307.5 ≈ **12** |

Same GPU, same model, same requests: a factor of six in concurrency. [Lesson 20.2](../l02-paged-kv-allocation/) explains where the factor comes from (fragmentation) and how paging removes it.

## A prompt that starts in milliseconds

The second number is about time. TTFT (time to first token, the delay before a streamed answer starts) is dominated by **prefill**, the pass that computes KV for every prompt token. Suppose a chat session has 3,000 tokens of history and a new 60-token question, and the entry tier prefills at about 1,400 tokens per second (an estimate for this model).

- If the engine kept the history's KV: compute only 60 tokens, 60 / 1,400 ≈ **43 ms**.
- If it did not: recompute all 3,060 tokens, about 3,060 / 1,400 ≈ **2.2 s**.

That is a factor of about 50 in TTFT, for one decision: whether the KV of a past prompt was still in memory. [Lesson 20.4](../l04-prefix-caching-basics/) makes this precise and does the same example on the cloud tier.

<div class="keyidea">KV memory is the scarce resource of LLM serving, and how an engine allocates, shares, reuses and evicts it changes concurrency by several times and time to first token by tens of times, on the same hardware.</div>

## An old problem with a new cost model

None of the mechanisms this week are new inventions. Operating systems solved the same problems for process memory decades ago, and the serving engines borrowed the solutions almost one for one.

| Operating systems | KV-cache management | Lesson |
|---|---|---|
| Paging and page tables | PagedAttention: fixed-size KV blocks and per-request block tables | 20.2 |
| `fork()` with copy-on-write | Parallel sampling and beam search sharing prompt blocks | 20.3 |
| The page cache (file data kept after use) | Prefix caching: KV kept after a request ends | 20.4 to 20.6 |
| Page replacement (LRU, working sets) | Block eviction and hit-rate curves | 20.7 |
| Swapping to disk | Offloading KV to CPU DRAM, SSD or a remote store | 20.8, 20.9 |

What changes is the **cost of a miss**. When an HTTP cache misses, it asks the origin server, and the cost is a network round trip. When a KV cache misses, there is no origin to ask: the GPU recomputes the prefix. Every miss therefore spends GPU time, the most expensive resource in the building, and delays the first token of that request and of everyone queued behind it.

This cost model is why the week ends with bandwidth arithmetic. Keeping KV in a slower tier only pays if fetching it back is faster than recomputing it, and that answer differs between an entry GPU and an H100.

## The route through the week

The lessons follow the life of a KV block, from allocation to reuse across a fleet.

<div class="flow"><div><b>Allocate</b><small>20.2 fragmentation and paging</small></div><div><b>Share</b><small>20.3 copy-on-write</small></div><div><b>Reuse</b><small>20.4 to 20.6 prefix caching in vLLM, SGLang and llama.cpp</small></div><div><b>Evict</b><small>20.7 policies and hit-rate curves</small></div><div><b>Spill</b><small>20.8 and 20.9 tiers and compression</small></div><div class="hot"><b>Fleet</b><small>20.10 the research frontier</small></div></div>

Then the lab puts numbers on it. You compute prefix hit rate against cache size on a public production trace (the Mooncake trace) in one pass, compare eviction policies, and replay multi-turn chat sessions against a real server to measure hit rate and TTFT. The exercises practise the arithmetic: fragmentation, the value of a cache, stack distances, buying a tier and reviewing a paper.

One theme connects all of it to the research track: reuse across many replicas, where Direction B of the course begins. Keep that question in mind as the lessons build up the single-node picture.

We start where the vLLM authors started: why reserving memory per request wastes most of it, and how paging fixes that.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2309.06180">Efficient Memory Management for Large Language Model Serving with PagedAttention</a> (Kwon et al., SOSP 2023): blocks, block tables and copy-on-write; start with the fragmentation measurements.</li>
<li><span class="tag">Book</span><b>Operating Systems: Three Easy Pieces</b> (Arpaci-Dusseau and Arpaci-Dusseau): the chapters on paging, TLBs, swapping and replacement policies are the background for this whole week.</li>
</ul>
