---
course: "ml-systems"
week: 20
kind: "lab"
order: 2
title: "A one-pass LRU prefix hit-rate curve"
minutes: 22
summary: "Build a stack-distance tool that computes the prefix hit rate of an LRU cache for every size in one pass over the Mooncake trace, and find the knees of the curve."
covers:
  - "LRU stack distances with a Fenwick tree"
  - "Counting prefix hits as the running maximum of distances"
  - "A self-test on a hand-checked trace"
  - "Plotting the curve and locating its knees on your tiers"
needs:
  - "Any machine with Python 3.10+ and matplotlib (CPU only)"
  - "Lab 1's trace file traces/mooncake_trace.jsonl and budget table"
  - "About 45 minutes"
chapters:
  - { t: "0:00", title: "The task: every cache size from one pass" }
  - { t: "2:30", title: "From stack distances to prefix hits" }
  - { t: "6:00", title: "The Fenwick tree, line by line" }
  - { t: "10:00", title: "Self-test on A B A C B A" }
  - { t: "12:30", title: "Running the trace and plotting the curve" }
  - { t: "16:00", title: "Two knees: system prompts and conversations" }
---

## The problem

[Lesson 20.7](../l07-eviction-hit-rate-curves/) showed that an access hits in an LRU cache of size C exactly when its stack distance is below C, and that for prefix caching a prompt's first j + 1 blocks hit only when the **largest** distance among them is below C. Together these give the token hit rate for every cache size from a single pass over a trace.

Your task is to build that tool, `bench/prefix_stack.py`, check it on a sequence you can verify by hand, run it on the Mooncake trace from [Lab 1](../lab01-inspect-mooncake-trace/), and plot hit rate against cache size.

**Deliverable:** `results/w20/mooncake_curve.jsonl`, the plot `results/w20/mooncake_curve.png` with your GPU and host-RAM budgets marked, and an entry in `notes/w20.md` answering: where is the knee of the Mooncake curve, in blocks and in GiB for an 8B model, and does it fit in your GPU or your host RAM?

## Before you start

You need Lab 1's trace and budget table, and matplotlib for the plot.

```bash
cd mlsys-testbed
wc -l traces/mooncake_trace.jsonl          # 23608
cat results/w20/kv_budget.txt
python3 -c "import matplotlib; print(matplotlib.__version__)"
```

## Steps

1. Write `bench/prefix_stack.py`. For each block access it computes the LRU stack distance (distinct blocks touched since the previous access to that block), keeps the running maximum over the prompt so far, and records how many tokens that block contributes. Then, for each cache size C = 2^k, the token hit rate is the share of tokens whose running maximum is below C.
   ```python
   # bench/prefix_stack.py: one-pass LRU prefix hit-rate curve from a hashed-block trace
   import argparse, json
   p = argparse.ArgumentParser(); p.add_argument("trace")
   p.add_argument("--hash-key", default="hash_ids"); p.add_argument("--len-key", default="input_length")
   p.add_argument("--block", type=int, default=512)            # tokens per hashed block in the trace
   p.add_argument("--kv-bytes", type=float, default=131072)    # KV bytes per token of the model you assume
   p.add_argument("--min-pow", type=int, default=2)            # smallest cache size is 2**min_pow blocks
   p.add_argument("--max-pow", type=int, default=18)           # largest cache size is 2**max_pow blocks
   a = p.parse_args()
   reqs = [(d[a.hash_key], d[a.len_key]) for d in map(json.loads, open(a.trace))]
   N = sum(len(hs) for hs, _ in reqs)
   bit = [0] * (N + 1)        # Fenwick tree over access times: 1 marks the latest access of some block
   def add(i, v):
       while i <= N: bit[i] += v; i += i & -i
   def pre(i):                # number of marks at times 1..i
       s = 0
       while i > 0: s += bit[i]; i -= i & -i
       return s
   last, need, tot, T = {}, [], 0, 0
   for hs, n in reqs:
       tot += n; worst = 0
       for j, h in enumerate(hs):
           T += 1
           if h in last:      # stack distance = distinct blocks touched since the last access to h
               d = pre(T - 1) - pre(last[h]); add(last[h], -1)
           else:
               d = float("inf")
           add(T, 1); last[h] = T
           worst = max(worst, d)          # a prefix of j+1 blocks hits iff every distance in it is < C
           need.append((worst, min((j + 1) * a.block, n) - min(j * a.block, n)))
   for k in range(a.min_pow, a.max_pow + 1):   # default: 4 blocks (256 MiB for an 8B model) upward
       c = 2 ** k
       hit = sum(t for w, t in need if w < c)
       print(json.dumps(dict(policy="lru", blocks=c, gib=round(c * a.block * a.kv_bytes / 2**30, 2),
                             hit=round(hit / tot, 4))))
   ```
   <div class="expect">The file saves without output. It uses only the standard library.</div>
2. Test it on a trace you can check by hand: the sequence A B A C B A from Lesson 20.7, as six one-block requests of 512 tokens. The lesson's answer is 0, 1 and 3 hits for sizes 1, 2 and 3, so the tool must print hit rates 0, 1/6 and, for size 4, 3/6.
   ```bash
   python3 -c "
   import json
   for b in 'ABACBA': print(json.dumps(dict(timestamp=0, input_length=512, output_length=1, hash_ids=[b])))
   " > traces/tiny.jsonl
   python3 bench/prefix_stack.py traces/tiny.jsonl --min-pow 0 --max-pow 2
   ```
   <div class="expect">Three lines with blocks 1, 2 and 4 and hit 0.0, 0.1667 and 0.5.</div>
3. Run the tool on the Mooncake trace. It handles about 409,000 block accesses in a few seconds.
   ```bash
   python3 bench/prefix_stack.py traces/mooncake_trace.jsonl | tee results/w20/mooncake_curve.jsonl
   ```
   <div class="expect">17 lines for 4 to 262,144 blocks. The hit rate rises from near 0 at 4 blocks, flattens around 0.34 to 0.36 between about 256 and 2,048 blocks, rises again, and levels off near 0.57.</div>
4. Write `analysis/plot_curve.py`. It plots the curve on a log scale of GiB and draws a dashed line at each budget you pass with `--mark`. It also accepts the policy simulations of Lab 3 later through `--policies`.
   ```python
   # analysis/plot_curve.py: plot the one-pass LRU curve and the simulated policies
   import argparse, json
   import matplotlib; matplotlib.use("Agg")
   import matplotlib.pyplot as plt
   p = argparse.ArgumentParser(); p.add_argument("curve"); p.add_argument("--policies", default="")
   p.add_argument("--block", type=int, default=512); p.add_argument("--kv-bytes", type=float, default=131072)
   p.add_argument("--mark", default="")   # e.g. "GPU KV=2,host RAM=16" (GiB)
   p.add_argument("--out", default="results/w20/mooncake_curve.png")
   a = p.parse_args()
   gib = lambda blocks: blocks * a.block * a.kv_bytes / 2**30
   curve = [json.loads(l) for l in open(a.curve)]
   pol = [json.loads(l) for l in open(a.policies)] if a.policies else []
   fig, ax = plt.subplots(figsize=(7, 4))
   ax.plot([gib(r["blocks"]) for r in curve], [r["hit"] for r in curve], "-o", ms=3, label="LRU, one pass")
   for name, m in (("fifo", "s"), ("lru_tail", "^")):
       pts = [r for r in pol if r["policy"] == name]
       ax.plot([gib(r["blocks"]) for r in pts], [r["hit"] for r in pts], m, label=name + " (simulated)")
   for item in filter(None, a.mark.split(",")):
       label, size = item.split("="); ax.axvline(float(size), ls="--", c="gray")
       ax.text(float(size), 0.02, " " + label, rotation=90, va="bottom", fontsize=8)
   ax.set_xscale("log", base=2); ax.set_ylim(0, None)
   ax.set_xlabel(f"cache size (GiB of KV at {a.kv_bytes:.0f} B/token)"); ax.set_ylabel("token prefix hit rate")
   ax.grid(alpha=0.3); ax.legend(); fig.tight_layout(); fig.savefig(a.out, dpi=150)
   print("wrote", a.out)
   ```
   ```bash
   python3 analysis/plot_curve.py results/w20/mooncake_curve.jsonl \
     --mark "entry GPU KV=2,entry host RAM=16,H100 KV=60"
   ```
   <div class="expect">wrote results/w20/mooncake_curve.png; the figure shows an S-shaped rise, a long plateau, and a second rise to the far right of every marked budget.</div>
5. Locate the knee. Print the gain from each doubling of the cache; a knee is where the gain per doubling falls below about one percentage point.
   ```bash
   python3 -c "
   import json
   c = [json.loads(l) for l in open('results/w20/mooncake_curve.jsonl')]
   for x, y in zip(c, c[1:]): print(f\"{x['blocks']:>7} -> {y['blocks']:>7} blocks: {100*(y['hit']-x['hit']):+.2f} points\")
   "
   ```
   <div class="expect">Large gains (6 to 12 points per doubling) between 8 and 64 blocks, under 1 point between 256 and 1,024 blocks, large gains again between 2,048 and 32,768, then almost nothing.</div>
6. Answer the deliverable question in `notes/w20.md`, with the hit rate your own GPU and host RAM would reach.

## Check your result

- The tiny trace must give exactly 0, 1/6 and 1/2. Any other result means the distance or the running maximum is wrong.
- The curve must never decrease with cache size: an LRU cache of size 2C always holds everything a cache of size C holds (the inclusion property that makes stack distances work).
- The curve's maximum must stay below Lab 1's ceiling on reuse plus the partial-block effect: about 0.57 for this trace. A value above about 0.6 means you counted block hits instead of prefix hits.
- At the largest sizes the curve must be flat: once C exceeds the number of distinct blocks touched between any two reuses, only compulsory misses remain.
- Lab 3 will simulate LRU directly at eight sizes; those values must equal this curve's to the fourth decimal.

## Worked solution

The finished code is in Steps 1 and 4. The run below used the Mooncake trace downloaded on 2026-12-11 and the default 128 KiB per token; your hit rates should match exactly, because the trace is fixed and the algorithm is deterministic.

```text
{"policy": "lru", "blocks": 4, "gib": 0.25, "hit": 0.0031}
{"policy": "lru", "blocks": 8, "gib": 0.5, "hit": 0.0117}
{"policy": "lru", "blocks": 16, "gib": 1.0, "hit": 0.1362}
{"policy": "lru", "blocks": 32, "gib": 2.0, "hit": 0.2137}
{"policy": "lru", "blocks": 64, "gib": 4.0, "hit": 0.275}
{"policy": "lru", "blocks": 128, "gib": 8.0, "hit": 0.3207}
{"policy": "lru", "blocks": 256, "gib": 16.0, "hit": 0.3431}
{"policy": "lru", "blocks": 512, "gib": 32.0, "hit": 0.3496}
{"policy": "lru", "blocks": 1024, "gib": 64.0, "hit": 0.3522}
{"policy": "lru", "blocks": 2048, "gib": 128.0, "hit": 0.3595}
{"policy": "lru", "blocks": 4096, "gib": 256.0, "hit": 0.3849}
{"policy": "lru", "blocks": 8192, "gib": 512.0, "hit": 0.4547}
{"policy": "lru", "blocks": 16384, "gib": 1024.0, "hit": 0.5157}
{"policy": "lru", "blocks": 32768, "gib": 2048.0, "hit": 0.5602}
{"policy": "lru", "blocks": 65536, "gib": 4096.0, "hit": 0.5698}
{"policy": "lru", "blocks": 131072, "gib": 8192.0, "hit": 0.5706}
{"policy": "lru", "blocks": 262144, "gib": 16384.0, "hit": 0.5707}
```

How the code works, in four steps:

1. **One mark per block.** The Fenwick tree `bit` is indexed by access time T. At any moment it holds a 1 at the time of each block's most recent access and 0 elsewhere. `add` changes one entry and `pre(i)` sums entries 1 to i, each in O(log N).
2. **Distance as a range count.** When block h is accessed again, the number of distinct blocks touched since its last access is the number of marks strictly after `last[h]` and before now: `pre(T − 1) − pre(last[h])`. Then h's old mark is removed and a new one set at T.
3. **Prefix rule.** `worst` is the largest distance seen so far in this prompt, infinity after any first-time block. Block j's tokens count as a hit in a cache of size C only if `worst < C`, which encodes "every earlier block of this prompt also hit".
4. **All sizes at once.** The list `need` holds (worst, tokens) per block access. Each cache size is then one sum over that list; no cache is ever simulated.

Reading the curve: there are **two knees**, which is the main finding.

1. **First knee, about 256 blocks (16 GiB for an 8B model), hit rate 0.34.** From 8 to 256 blocks each doubling adds 2 to 12 points; from 256 to 1,024 each adds under 1 point. This part of the working set is the shared roots that Lab 1 found (three first blocks start 99.9 percent of requests) plus their popular continuations.
2. **Plateau to about 2,048 blocks (128 GiB).** More memory buys almost nothing here.
3. **Second knee, about 32,768 blocks (2 TiB), hit rate 0.56,** which is 98 percent of the 0.571 maximum. This is reuse of long per-conversation and per-document prefixes whose reuse distance is large: other traffic touches hundreds of gigabytes of KV before the same session returns.

On our tiers, with 128 KiB per token: the entry GPU's 32 blocks reach **0.21**; 16 GiB of entry host RAM (256 blocks) reaches **0.34**, the first knee; an H100's roughly 960 blocks reach about **0.35**, barely more than host RAM. Neither a GPU nor one host reaches the second knee. Only a pooled store of terabytes of DRAM and SSD across a cluster does, which is precisely Mooncake's design argument ([Lesson 20.9](../l09-tiered-kv-systems/)).

Model answer for `notes/w20.md`: "The Mooncake curve has a first knee at about 256 blocks (16 GiB at 8B size, hit rate 0.34) and a second at about 32,768 blocks (2 TiB, 0.56). The first fits in host RAM on the entry tier but not on its GPU (32 blocks, 0.21); the second fits nowhere on one machine and needs a pooled tier." Note also the caveat that one trace replayed into one cache is an idealisation: a fleet with many replicas splits this traffic, which is the starting point of open problem w20-1.

## Common mistakes

- **Counting block hits instead of prefix hits.** Dropping the running maximum (using `d` instead of `worst`) inflates the curve, because later blocks of a prompt are counted even after an earlier block missed.
- **Off-by-one in the distance.** The distance counts distinct **other** blocks, `pre(T − 1) − pre(last[h])`, and an access hits when the distance is strictly below C. Using `<=` or `pre(T)` shifts the curve by one size; the tiny trace catches this.
- **Forgetting to remove the old mark.** Without `add(last[h], -1)` a block is counted once per past access, distances grow with time, and the curve sags.
- **Ending the size sweep too early.** Stopping at 16,384 blocks (2^14) leaves the curve still rising steeply; with `--max-pow 18` you see where it levels off. Always extend a curve until it is flat.
- **Plotting on a linear x axis.** Cache sizes span five orders of magnitude; on a linear axis both knees collapse into the left edge. Use the log scale in the script.
