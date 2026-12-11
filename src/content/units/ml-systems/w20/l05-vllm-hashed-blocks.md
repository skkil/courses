---
course: "ml-systems"
week: 20
kind: "lesson"
order: 5
title: "vLLM's prefix cache: chained block hashes"
minutes: 9
summary: "How does vLLM find, keep and evict cached KV blocks, and why do details such as full blocks only, reverse-order freeing and a cache salt matter?"
covers:
  - "Chained block hashes with extra keys, and why only full blocks are cached"
  - "The free block queue: LRU eviction with tail-first ordering"
  - "Where the code lives in vLLM's V1 core"
  - "The timing side channel and the cache salt"
chapters:
  - { t: "0:00", title: "Finding a prefix with one hash per block" }
  - { t: "1:40", title: "What goes into a block hash" }
  - { t: "3:10", title: "Freed but not forgotten: the free block queue" }
  - { t: "5:00", title: "Tail-first eviction, step by step" }
  - { t: "6:40", title: "The code, and hybrid models" }
  - { t: "7:40", title: "A timing side channel and the cache salt" }
recap:
  - "vLLM identifies each full block by a hash of its parent block's hash, its token IDs and extra keys such as the LoRA adapter, multimodal input hashes and an optional cache salt."
  - "Because each hash includes its parent's, one hash names the whole prefix up to that block, and lookup walks the prompt's blocks until the first miss."
  - "Blocks whose reference count reaches zero stay in the hash map on a free queue; new allocations take the queue's head, which makes eviction LRU."
  - "A finished request's blocks are freed in reverse order, so its private tail is evicted before its shared head."
  - "Prefix caching leaks, through time to first token, whether someone sent a prefix before; per-tenant cache salts close that channel."
---

[Lesson 20.4](../l04-prefix-caching-basics/) showed that reusing a prompt's leading KV is exact and saves hit tokens / R_prefill. An engine still has to answer three practical questions for every new request: which of my blocks match this prompt, which blocks do I keep when the request ends, and which do I throw away when memory runs out? This lesson follows vLLM's answers, which its design documentation calls automatic prefix caching.

## One hash per block, chained

vLLM caches only **full** blocks (16 tokens by default). It names each full block by a hash computed from three inputs:

1. the **hash of the previous block** in the same prompt (the parent hash; the first block has none),
2. the **token IDs** in this block,
3. **extra keys** that change what the KV means: the LoRA adapter, hashes of multimodal inputs (an image changes the KV of the tokens that represent it), and an optional **cache salt**.

Chaining the parent hash is the important trick. Block j's hash depends on block j − 1's hash, which depends on block j − 2's, and so on back to token 0. So **one hash identifies the entire prefix** up to the end of that block. Two blocks with the same tokens at the same position but different histories get different hashes, which is exactly right, because their KV differs.

Lookup is then a short walk. For a new prompt, hash block 0 and look it up; if found, hash block 1 with block 0's hash as parent; continue until the first miss. Every block before the miss is a hit, and the walk never needs to compare token sequences.

Why only full blocks? A block that is still filling has tokens yet to come, so its contents, and therefore its hash, are not final. A 1,000-token shared prompt with 16-token blocks gives 62 cacheable blocks (992 tokens); the last 8 tokens are recomputed. This is the coarseness cost of larger blocks mentioned in [Lesson 20.2](../l02-paged-kv-allocation/).

The hash function is configurable with `--prefix-caching-hash-algo`. The current design documentation gives `sha256` as the default since v0.11 (the documentation notes that keys in earlier versions were not guaranteed to be collision-free), and offers `sha256_cbor` when hashes must be reproducible across Python or vLLM versions.

## Freed but not forgotten: the free block queue

When a request finishes, its blocks' reference counts drop. A block at count zero is not erased. It moves to a **free block queue**, a doubly linked list of blocks available for reuse, **while staying in the hash map**. Two things can then happen to it:

- **Revival.** A new request whose prefix hashes to this block finds it in the hash map, removes it from the free queue and increments its count. The KV was never overwritten, so the hit is free.
- **Eviction.** When the engine needs a fresh block, it takes the block at the **head** of the free queue, removes its hash from the map and overwrites it.

Freed blocks join the queue at the tail, and revived blocks leave it, so the head is always the block that has gone longest without use. That makes eviction **LRU** (least recently used) with no extra bookkeeping.

### Tail-first ordering

One more detail turns plain LRU into something smarter. When a request finishes, vLLM appends its freed blocks to the queue in **reverse order**: last block first, first block last.

Walk through a finished request with blocks [S1, S2, D1, D2, Q1], where S1 and S2 hold a system prompt shared by many users, D1 and D2 a document, and Q1 this user's private question.

1. The free queue receives Q1, D2, D1, S2, S1, in that order, at its tail.
2. Of these five, Q1 is now nearest the head, so it is evicted first; S1 is evicted last.
3. Q1's hash names the longest, most specific prefix (system prompt plus document plus this question), which is the least likely to be requested again. S1's hash names just the system prompt, which the next user will almost certainly send.

So within one request, the private tail goes before the shared head. This small decision implements "keep the shared root, drop the private tail", and the lab shows on a production trace that it matters most when the cache is small.

<div class="keyidea">Chained hashes let one lookup per block find the longest cached prefix, and keeping freed blocks in the hash map on an LRU queue, freed tail first, keeps shared prefixes alive while private suffixes are recycled.</div>

## Where the code lives

The implementation is in vLLM's V1 core:

- `vllm/v1/core/kv_cache_manager.py`: `KVCacheManager`, the interface the scheduler calls. For every waiting request, before allocating, the scheduler asks it for the longest cached prefix ([Week 19](../../w19/) showed where this sits in the scheduling loop).
- `vllm/v1/core/kv_cache_utils.py`: `KVCacheBlock` (block ID, reference count, hash, links for the free queue) and the hashing helpers.
- A block pool that owns the free queue and the hash map, and hands out and takes back blocks.

**Hybrid models** mix full-attention layers with sliding-window or state-space layers. A sliding-window layer only keeps the last few thousand tokens, and a state-space layer has a fixed-size state instead of per-token KV, so "the KV of the first k tokens" means something different per layer type. vLLM gives each layer type its own manager and caching rules; the scheduler configuration's `disable_hybrid_kv_cache_manager` turns this off.

## A timing side channel and the cache salt

Sharing creates a leak. If a request's first token comes back suspiciously fast, its prefix was cached, which means someone else sent that prefix recently. An attacker who can guess candidate prefixes (a confidential document's opening, another customer's system prompt) can test them one by one and watch TTFT.

The **cache salt** closes the channel. vLLM injects the request's `cache_salt` into the hash of the first block, so every later hash in the chain differs too. Requests with different salts can never hit each other's blocks; requests with the same salt share as before.

Giving each tenant its own salt puts tenants in separate hash spaces at no cost to reuse within a tenant. [Week 35](../../w35/) returns to multi-tenant isolation.

SGLang and llama.cpp solve the same lookup problem with different data structures, which is where we go next.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://github.com/vllm-project/vllm/blob/main/docs/design/prefix_caching.md">vLLM design: Automatic Prefix Caching</a> (vLLM): block hashing with extra keys, the free queue and tail-first eviction, as implemented.</li>
<li><span class="tag">Docs</span><a href="https://docs.vllm.ai/en/latest/usage/metrics/">vLLM metrics</a> (vLLM): the prefix-cache counters read in the lab.</li>
</ul>
