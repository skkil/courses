---
course: "ml-systems"
week: 20
kind: "lab"
order: 3
title: "FIFO, LRU and tail-first LRU on a real trace"
minutes: 18
summary: "Simulate three eviction policies at fixed cache sizes on the Mooncake trace, validate the simulator against the one-pass curve, and explain when the policy matters."
covers:
  - "A direct prefix-cache simulator with three eviction orders"
  - "Validating the simulator against stack distances"
  - "Why tail-first ordering matters most when the cache is small"
needs:
  - "Any machine with Python 3.10+ and matplotlib (CPU only)"
  - "Lab 1's trace file and Lab 2's curve and plot script"
  - "About 40 minutes"
chapters:
  - { t: "0:00", title: "The task: does the eviction order matter?" }
  - { t: "2:00", title: "One simulator, three policies" }
  - { t: "6:00", title: "Validating against the one-pass curve" }
  - { t: "8:30", title: "Results: a 9-point gap at small sizes" }
  - { t: "12:00", title: "Why: a long prompt flushes its own root" }
  - { t: "15:30", title: "What this means for engines" }
---

## The problem

[Lesson 20.5](../l05-vllm-hashed-blocks/) described vLLM's tail-first rule (free a finished request's blocks last block first) and [Lesson 20.7](../l07-eviction-hit-rate-curves/) argued that blocks near the root of a shared prefix are worth more than private tails. Does that matter on real traffic, and when?

Your task is to write `bench/policy_sim.py`, a direct simulator of a prefix cache under three policies, run it on the Mooncake trace at sizes from 8 to 16,384 blocks, and compare:

- **FIFO**: evict the block inserted longest ago, never refreshing a block on reuse.
- **LRU**: evict the least recently used block; a request touches its blocks head to tail.
- **Tail-first LRU** (`lru_tail`): LRU, but a request touches its blocks tail to head, so its tail is older and is evicted first (vLLM's reverse-order freeing).

**Deliverable:** `results/w20/mooncake_policies.jsonl`, an updated `results/w20/mooncake_curve.png` showing the three policies, and an entry in `notes/w20.md` answering: how much do LRU, FIFO and tail-first LRU differ, at which cache sizes, and why?

## Before you start

You need the trace from [Lab 1](../lab01-inspect-mooncake-trace/) and the curve and plot script from [Lab 2](../lab02-one-pass-hit-curve/).

```bash
cd mlsys-testbed
ls traces/mooncake_trace.jsonl results/w20/mooncake_curve.jsonl analysis/plot_curve.py
```

## Steps

1. Write `bench/policy_sim.py`. An `OrderedDict` keeps blocks in eviction order (front = next victim). For each request, the simulator first counts the leading run of cached blocks (the usable prefix hit), then touches every block of the request in the policy's order, inserting misses and evicting from the front when over capacity.
   ```python
   # bench/policy_sim.py: simulate FIFO, LRU and tail-first LRU prefix caches at fixed sizes
   import argparse, json
   from collections import OrderedDict
   p = argparse.ArgumentParser(); p.add_argument("trace")
   p.add_argument("--hash-key", default="hash_ids"); p.add_argument("--len-key", default="input_length")
   p.add_argument("--block", type=int, default=512)
   p.add_argument("--sizes", default="8,16,32,64,256,1024,4096,16384")
   a = p.parse_args()
   reqs = [(d[a.hash_key], d[a.len_key]) for d in map(json.loads, open(a.trace))]
   tot = sum(n for _, n in reqs)
   def sim(cap, pol):
       cache, hit = OrderedDict(), 0          # insertion order = eviction order (front is evicted first)
       for hs, n in reqs:
           m = 0                              # leading run of cached blocks = usable prefix hit
           while m < len(hs) and hs[m] in cache: m += 1
           hit += min(m * a.block, n)
           # lru touches head to tail, so the tail is most recent and the head is evicted first;
           # lru_tail touches tail to head, so the tail is evicted first (vLLM's reverse-order free)
           for h in (hs[::-1] if pol == "lru_tail" else hs):
               if h in cache:
                   if pol != "fifo": cache.move_to_end(h)   # FIFO never refreshes a block
               else:
                   cache[h] = True
                   if len(cache) > cap: cache.popitem(last=False)
       return hit / tot
   for c in map(int, a.sizes.split(",")):
       for pol in ("fifo", "lru", "lru_tail"):
           print(json.dumps(dict(policy=pol, blocks=c, sim=True, hit=round(sim(c, pol), 4))))
   ```
   <div class="expect">The file saves without output.</div>
2. Run it on the trace. Each size and policy is one pass, so the whole run takes a few seconds.
   ```bash
   python3 bench/policy_sim.py traces/mooncake_trace.jsonl | tee results/w20/mooncake_policies.jsonl
   ```
   <div class="expect">24 lines, three policies at eight sizes. At every size lru_tail is at least as high as lru, and lru is higher than fifo.</div>
3. Validate the simulator against Lab 2. The simulated LRU and the one-pass LRU are two independent computations of the same quantity, so they must agree exactly.
   ```bash
   python3 -c "
   import json
   one = {r['blocks']: r['hit'] for r in map(json.loads, open('results/w20/mooncake_curve.jsonl'))}
   for r in map(json.loads, open('results/w20/mooncake_policies.jsonl')):
       if r['policy'] == 'lru': print(r['blocks'], r['hit'], one[r['blocks']], 'OK' if r['hit'] == one[r['blocks']] else 'MISMATCH')
   "
   ```
   <div class="expect">Eight lines, each ending in OK.</div>
4. Re-plot the curve with the simulated policies on top.
   ```bash
   python3 analysis/plot_curve.py results/w20/mooncake_curve.jsonl --policies results/w20/mooncake_policies.jsonl \
     --mark "entry GPU KV=2,entry host RAM=16,H100 KV=60"
   ```
   <div class="expect">The same curve as Lab 2, with orange squares (FIFO) slightly below it and green triangles (tail-first) well above it at the smallest sizes and on it from about 256 blocks.</div>
5. Tabulate the gaps in percentage points and write your explanation in `notes/w20.md`.
   ```bash
   python3 -c "
   import json
   h = {}
   for r in map(json.loads, open('results/w20/mooncake_policies.jsonl')): h[(r['policy'], r['blocks'])] = r['hit']
   for c in sorted({b for _, b in h}):
       print(f\"{c:>6} blocks  lru-fifo {100*(h['lru',c]-h['fifo',c]):+.2f}  tail-lru {100*(h['lru_tail',c]-h['lru',c]):+.2f}\")
   "
   ```
   <div class="expect">tail-lru is about +9.5 points at 8 blocks, shrinks with every doubling, and is near zero from 256 blocks; lru-fifo stays between about +0.1 and +3.2 points.</div>

## Check your result

- Simulated LRU must equal Lab 2's one-pass value at every shared size. A mismatch means one of the two programs is wrong; the tiny trace from Lab 2 helps decide which.
- Every policy's hit rate must rise (or stay level) with cache size; LRU has the inclusion property, and for this trace FIFO and tail-first also rise monotonically.
- All three policies must converge at large sizes, because when almost everything fits, the order of eviction stops mattering.
- No policy may exceed the infinite-cache ceiling of about 0.571 from Lab 2.
- The policy gap should be largest where the cache is smaller than a typical request (Lab 1 found about 17 blocks per request).

## Worked solution

The finished simulator is the code in Step 1. The run below used the Mooncake trace downloaded on 2026-12-11; your values should match exactly.

| Cache size (blocks) | 8B-model size | FIFO | LRU | Tail-first LRU | LRU − FIFO | Tail − LRU |
|---|---|---|---|---|---|---|
| 8 | 0.5 GiB | 0.0104 | 0.0117 | 0.1071 | +0.13 | +9.54 |
| 16 | 1 GiB | 0.1205 | 0.1362 | 0.1840 | +1.57 | +4.78 |
| 32 | 2 GiB | 0.1930 | 0.2137 | 0.2380 | +2.07 | +2.43 |
| 64 | 4 GiB | 0.2436 | 0.2750 | 0.2860 | +3.14 | +1.10 |
| 256 | 16 GiB | 0.3111 | 0.3431 | 0.3438 | +3.20 | +0.07 |
| 1,024 | 64 GiB | 0.3408 | 0.3522 | 0.3524 | +1.14 | +0.02 |
| 4,096 | 256 GiB | 0.3792 | 0.3849 | 0.3851 | +0.57 | +0.02 |
| 16,384 | 1 TiB | 0.4947 | 0.5157 | 0.5160 | +2.10 | +0.03 |

The validation step printed OK for all eight LRU sizes: the simulator and the stack-distance tool agree to the fourth decimal, which is strong evidence that both are correct.

How to read the results:

1. **Tail-first matters when the cache is smaller than a request.** At 8 blocks, tail-first LRU hits 10.7 percent of tokens and plain LRU 1.2 percent, a factor of nine. The mechanism: the average request has about 17 blocks. Plain LRU touches a request head to tail, so after the request, its own root block is the oldest of its blocks, and the request's later blocks push it out of an 8-block cache. Each long prompt flushes the very system-prompt block that the next request needs. Tail-first touches the root last, so the root stays most recent and survives. This is the classic scan problem of LRU, and reverse-order freeing is a cheap fix for it.
2. **The advantage fades with size.** At 32 blocks (the entry GPU's whole KV budget at 8B size) tail-first still adds 2.4 points; from 256 blocks on, the cache holds the shared roots under any LRU order and the gap is under 0.1 point.
3. **Refreshing on reuse matters at every size.** FIFO trails LRU by 1 to 3 points at most sizes, because FIFO evicts popular root blocks on schedule even though they are reused constantly. The gap is small only where hits are rare (8 blocks) or where both policies are on a plateau.

Model answer for `notes/w20.md`: "On the Mooncake trace, tail-first LRU beats LRU by 9.5 points at 8 blocks and 2.4 points at 32 blocks (the entry GPU's budget at 8B size), and by under 0.1 point from 256 blocks; LRU beats FIFO by 1 to 3 points at most sizes. The reason is that a request is longer than a small cache: head-to-tail LRU evicts the request's own shared root, while tail-first keeps it. Engines on small GPUs should keep tail-first (or leaf-only) eviction; on large caches the policy matters less than the size."

## Common mistakes

- **Counting all cached blocks instead of the leading run.** The `while` loop must stop at the first miss; counting every cached block of the request reproduces the per-block overestimate from Lesson 20.7.
- **Looking up after touching.** Hits must be counted before the request's blocks are inserted, or a request would hit on blocks it just inserted itself.
- **Letting FIFO refresh.** Calling `move_to_end` on a FIFO hit turns it into LRU and the two curves coincide.
- **Reversing the wrong way.** If tail-first comes out worse than LRU at small sizes, you probably touched head-first for `lru_tail`; the block touched last must be the head.
- **Comparing at one size only.** A single size can show a large gap or none (compare 8 and 256 blocks); always report the policies across the curve.
