---
course: "ml-systems"
week: 20
kind: "lesson"
order: 7
title: "Eviction, working sets and hit-rate curves"
minutes: 10
summary: "Which KV blocks should a full cache evict, and how can one pass over a trace tell you the hit rate for every possible cache size?"
covers:
  - "LRU and its refinements, and valuing a block by reuse times recompute saved per byte"
  - "Working sets and the knee of a hit-rate curve"
  - "Computing the whole LRU curve in one pass with stack distances"
  - "Counting prefix hits, not block hits"
chapters:
  - { t: "0:00", title: "The cache is full: what goes?" }
  - { t: "1:20", title: "LRU, tail-first, leaf-only, and a value per byte" }
  - { t: "3:00", title: "Working sets and the knee" }
  - { t: "4:20", title: "Stack distances: every cache size in one pass" }
  - { t: "6:40", title: "Prefix hits versus block hits" }
  - { t: "7:50", title: "Engineer's view: a CDN whose misses cost GPU seconds" }
  - { t: "9:20", title: "Recap" }
recap:
  - "LRU is the default eviction policy everywhere, refined by tail-first ordering in vLLM and leaf-only eviction in SGLang."
  - "A better policy values a block by its reuse probability times the recompute time it saves, per byte it holds."
  - "Hit rate rises with cache size and flattens past the workload's working set; the knee tells you how much cache is worth buying."
  - "An access hits in an LRU cache of size C exactly when its stack distance (distinct blocks touched since its last use) is below C, so one histogram of distances gives the whole curve."
  - "For prefix caching, only the leading run of hits from the start of a prompt is usable, so count prefix hits, not individual block hits."
---

[Lesson 20.5](../l05-vllm-hashed-blocks/) and [Lesson 20.6](../l06-radix-trees-and-slots/) showed how engines find cached prefixes. When memory is full, something must go. This lesson asks two questions: which block should be evicted, and how much cache does a workload need before more stops helping? The second has an elegant answer from 1970 that the lab applies to a production trace.

## Eviction policies

**LRU** (least recently used: evict the block untouched for longest) is the default in every engine. Each engine refines it in the same direction.

- **vLLM: tail-first.** A finished request's blocks enter the LRU queue last block first, so its private tail is evicted before its shared head.
- **SGLang: leaf-only.** Only unreferenced leaves of the radix tree can be evicted, so a shared root is never evicted while any suffix below it survives.

Both refinements encode the same intuition, and it can be made explicit. A block is worth keeping in proportion to what it is expected to save, per byte it occupies:

<div class="formula">value(block) ≈ P(reuse before eviction) × (recompute time saved) / bytes held</div>

Blocks near the root of a popular prefix score high on both factors. They are reused often, and a hit on block j saves recomputing everything before it too, since a miss at the root makes every later block useless. Long private tails score low: they are rarely reused. Classic cost-aware caching (for example the GreedyDual-Size family from web caching) uses exactly this kind of value.

With lower memory tiers available ([Lesson 20.8](../l08-fetch-or-recompute/)), the question changes from "evict or keep" to "demote to where, or drop and recompute". The answer depends on the bandwidth of each tier, which the next lesson turns into a single break-even number.

## Working sets and the knee

Whether a cache of size C helps depends on the workload's **working set**: the set of blocks it reuses within a typical reuse interval (Denning's concept from 1968). As C grows, the hit rate rises; once C covers the working set, it flattens. The bend is the **knee** of the hit-rate curve.

The knee answers a budget question. Below it, every extra gigabyte of cache buys hit rate, and therefore prefill time. Past it, the same gigabyte would do more as batch capacity ([Week 19](../../w19/)). Real traces can have more than one knee, for example one for shared system prompts and a much larger one for per-user conversation history; the lab finds exactly that.

## Stack distances: the whole curve in one pass

Computing the curve naively needs one cache simulation per size. **Stack-distance analysis** (Mattson, Gecsei, Slutz and Traiger, 1970) computes it for every size at once. It rests on one property of LRU: a cache of size C always holds exactly the C most recently used distinct blocks.

Define, for each access, its **LRU stack distance**: the number of distinct other blocks touched since the previous access to the same block (infinity for a first access). Then:

<div class="formula">an access hits in an LRU cache of size C &nbsp;⇔&nbsp; its stack distance &lt; C</div>

So a single histogram of distances is the whole hit-rate curve: hits(C) is the number of accesses with distance below C.

**Worked example.** Access sequence A B A C B A.

| Access | A | B | A | C | B | A |
|---|---|---|---|---|---|---|
| Distinct blocks since last use | ∞ | ∞ | 1 (B) | ∞ | 2 (A, C) | 2 (C, B) |

- C = 1: no distance below 1, so 0 hits.
- C = 2: one distance below 2 (the third access), so 1 hit.
- C = 3: three distances below 3, so 3 hits; C = 4 adds nothing, so the curve is already flat.

Simulating LRU caches of sizes 1, 2 and 3 gives the same 0, 1 and 3 hits. On a trace of hundreds of thousands of accesses, a Fenwick tree (a binary indexed tree over access times) counts the distinct blocks between two times in O(log N), so the lab computes the full curve for the Mooncake trace in a couple of seconds in pure Python.

<div class="keyidea">An LRU cache of size C hits exactly the accesses whose stack distance is below C, so one pass over a trace yields the hit-rate curve for every cache size, and its knee shows how much cache the workload is worth.</div>

## Prefix hits, not block hits

Prefix caching adds one subtlety. Block j's KV depends on every token before it. If block j is in cache but block j − 1 is not, block j cannot be used without recomputing everything before it, which recomputes block j anyway. Only the **leading run of hits** from the start of the prompt saves work.

So per-block hit counts overstate the benefit. The correct count, per request, is the longest run of consecutive hits starting at block 0. With stack distances this is easy: a prefix of j + 1 blocks hits in a cache of size C exactly when the **largest** distance among those blocks is below C. The lab's scripts track that running maximum.

Count tokens, not requests, because tokens map to prefill time and cost.

<div class="lens"><h4>A KV cache is a CDN whose misses cost GPU seconds</h4><p style="margin:0">Every cache-design question from web backends comes back. What is the key (token hash, tenant salt, LoRA ID, model version)? How do you count hits: by request or by token (for prefix caching, token hit rate is what maps to TTFT and cost)? Where is the knee of the size-hit curve, and is the next gigabyte worth more as cache or as batch capacity? How do you route requests with the same key to the same server (consistent hashing on the prefix, <a href="../../w28/">Week 28</a>)? And how do you invalidate (a model or tokenizer change invalidates everything)? Export the token hit rate as a first-class metric, alert when it drops after an application release, and review prompt layout like you review database indexes: the cheapest GPU-hour is the one a cache hit makes unnecessary.</p></div>

If the knee lies beyond GPU memory, the cache has to live somewhere slower. Whether that pays is the subject of the next lesson.

## Go deeper

<ul class="reads">
<li><span class="tag">Classic paper</span><b>Evaluation Techniques for Storage Hierarchies</b> (Mattson, Gecsei, Slutz, Traiger, IBM Systems Journal 1970): stack distances and one-pass hit-rate curves, used in the lab.</li>
<li><span class="tag">Classic paper</span><b>The Working Set Model for Program Behavior</b> (Denning, CACM 1968): the concept behind the knee of every hit-rate curve.</li>
<li><span class="tag">Paper</span><a href="https://usenix.org/conference/fast25/presentation/qin">Mooncake: Trading More Storage for Less Computation</a> (Qin et al., FAST 2025): a KV-centric architecture that pools cluster DRAM and SSD; the source of the lab's trace.</li>
</ul>
