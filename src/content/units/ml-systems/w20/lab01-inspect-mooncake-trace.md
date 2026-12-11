---
course: "ml-systems"
week: 20
kind: "lab"
order: 1
title: "Download and inspect the Mooncake trace"
minutes: 15
summary: "Download a public production trace of hashed prompt blocks, check its format, and convert its block counts into gigabytes of KV on each hardware tier."
covers:
  - "Fetching and validating the Mooncake FAST 2025 trace"
  - "Summary statistics: requests, block accesses, distinct blocks, popular first blocks"
  - "Converting 512-token blocks into GiB of KV for your model and memory budgets"
needs:
  - "Any machine with Python 3.10+ (CPU only)"
  - "Project A repository mlsys-testbed with env/capture.sh"
  - "About 30 minutes"
chapters:
  - { t: "0:00", title: "The task: what a hashed-block trace is" }
  - { t: "2:00", title: "Download and look at the first records" }
  - { t: "4:30", title: "Summary statistics in one script" }
  - { t: "8:00", title: "From blocks to gigabytes on each tier" }
  - { t: "11:00", title: "Reading the numbers and the notes entry" }
---

## The problem

Before simulating any cache you need to trust your trace. The **Mooncake trace** is one hour of real request arrivals from the Kimi serving platform, released with the Mooncake paper (FAST 2025). It contains no text: each prompt is a list of `hash_ids`, one ID per 512-token block, so two requests with the same leading IDs share a prefix ([Lesson 20.4](../l04-prefix-caching-basics/) explained why only leading matches count). That is exactly the information a prefix cache sees, which makes the trace ideal for cache studies.

Your task:

1. Download the trace into Project A and record the environment.
2. Confirm the record format the later scripts assume.
3. Compute summary statistics with `analysis/trace_stats.py`.
4. Convert 512-token blocks into GiB of KV for an 8B model and mark which cache sizes fit on your GPU and in your host RAM.

**Deliverable:** `results/w20/env.txt`, `results/w20/trace_stats.txt`, `results/w20/kv_budget.txt`, and a first entry in `notes/w20.md` answering: how many requests and distinct blocks are there, what is the largest fraction of block accesses any cache could ever serve, and how many trace blocks fit in your GPU's KV budget and in your host RAM?

## Before you start

You need the Project A layout from [Week 1](../../w01/) and [Week 2](../../w02/): a repository `mlsys-testbed/` with `env/`, `bench/`, `analysis/`, `results/` and `notes/`, and `env/capture.sh`, which records machine state next to every measurement. Python 3.10 or newer is enough; this problem uses only the standard library.

```bash
cd mlsys-testbed
ls env/capture.sh bench analysis results notes
python3 --version
```

## Steps

1. Create the week's folders and record the environment. Every number you produce this week will sit next to this record.
   ```bash
   mkdir -p results/w20 traces
   bash env/capture.sh results/w20/env.txt
   ```
   <div class="expect">results/w20/env.txt exists and names your CPU, memory, operating system and Python version.</div>
2. Download the trace from the Mooncake repository. It is a JSON Lines file (one JSON object per line) of about 4.4 MB.
   ```bash
   curl -L -o traces/mooncake_trace.jsonl \
     https://raw.githubusercontent.com/kvcache-ai/Mooncake/refs/heads/main/FAST25-release/arxiv-trace/mooncake_trace.jsonl
   wc -l traces/mooncake_trace.jsonl
   head -c 400 traces/mooncake_trace.jsonl; echo
   ```
   <div class="expect">wc reports 23608 lines. Each record has timestamp, input_length, output_length and hash_ids, for example {"timestamp": 0, "input_length": 6755, "output_length": 500, "hash_ids": [0, 1, 2, ...]}.</div>
   <div class="pitfall">The later scripts assume the keys hash_ids and input_length and a block size of 512 tokens. Confirm this against the repository's description in FAST25-release/ before relying on it; if a future version renames a key, pass --hash-key or --len-key instead of editing the code.</div>
3. Write `analysis/trace_stats.py`. It counts requests, block accesses and distinct blocks, checks that each request has ⌈input_length / 512⌉ block IDs, and lists the most common first blocks (shared system prompts show up there).
   ```python
   # analysis/trace_stats.py: first look at a hashed-block trace (Mooncake format)
   import argparse, json
   from collections import Counter
   p = argparse.ArgumentParser(); p.add_argument("trace")
   p.add_argument("--hash-key", default="hash_ids"); p.add_argument("--len-key", default="input_length")
   p.add_argument("--block", type=int, default=512)
   p.add_argument("--kv-bytes", type=float, default=131072)      # KV bytes per token (8B model, BF16 KV)
   a = p.parse_args()
   reqs = [json.loads(line) for line in open(a.trace)]
   hs = [r[a.hash_key] for r in reqs]; n = [r[a.len_key] for r in reqs]
   blocks = sum(len(h) for h in hs); uniq = len({b for h in hs for b in h})
   bad = sum(1 for h, L in zip(hs, n) if len(h) != -(-L // a.block))   # expect ceil(len / block) IDs
   first = Counter(h[0] for h in hs if h)
   span = (reqs[-1]["timestamp"] - reqs[0]["timestamp"]) / 1000       # Mooncake timestamps are in ms
   print(f"requests            {len(reqs)}")
   print(f"time span           {span:.0f} s")
   print(f"input tokens        mean {sum(n)/len(n):.0f}, max {max(n)}, total {sum(n)}")
   print(f"block accesses      {blocks}")
   print(f"distinct blocks     {uniq}  ({uniq * a.block * a.kv_bytes / 2**30:.1f} GiB of KV at {a.kv_bytes:.0f} B/token)")
   print(f"IDs != ceil(len/{a.block}) {bad}")
   print(f"upper bound on block reuse  {1 - uniq / blocks:.3f}")
   print(f"most common first block: {first.most_common(3)}")
   ```
   <div class="expect">The file saves without output; the next step runs it.</div>
4. Run it and keep the output.
   ```bash
   python3 analysis/trace_stats.py traces/mooncake_trace.jsonl | tee results/w20/trace_stats.txt
   ```
   <div class="expect">About 23,600 requests over 3,600 s, a mean input near 8,600 tokens, about 409,000 block accesses, about 183,000 distinct blocks, 0 mismatched records, and a first-block list dominated by a few IDs.</div>
5. Write `analysis/kv_budget.py`, which converts memory budgets into trace blocks for a given KV size per token, and run it for your tiers. Use your own KV budget from [Week 5](../../w05/)'s calculator; the values below are the course's estimates for an 8B model at 128 KiB per token.
   ```python
   # analysis/kv_budget.py: how many 512-token trace blocks fit in each memory budget
   import argparse
   p = argparse.ArgumentParser()
   p.add_argument("--kv-bytes", type=float, default=131072)   # KV bytes per token of your model
   p.add_argument("--block", type=int, default=512)           # tokens per trace block
   p.add_argument("--budget", action="append", default=[])    # NAME=GiB, repeatable
   a = p.parse_args()
   blk = a.block * a.kv_bytes
   print(f"one {a.block}-token block = {blk / 2**20:.1f} MiB at {a.kv_bytes:.0f} B/token")
   for item in a.budget:
       name, gib = item.split("="); n = float(gib) * 2**30 / blk
       print(f"{name:<22} {float(gib):8.1f} GiB  -> {n:9.0f} blocks")
   ```
   ```bash
   python3 analysis/kv_budget.py --budget "entry GPU KV=2" --budget "entry host RAM=16" \
     --budget "H100 KV=60" --budget "cloud host DRAM=256" | tee results/w20/kv_budget.txt
   ```
   <div class="expect">One 512-token block is 64.0 MiB at 131072 B/token; 2 GiB holds 32 blocks, 16 GiB 256, 60 GiB 960 and 256 GiB 4096.</div>
6. Start `notes/w20.md` with the four answers listed in the deliverable, each with the number and the file it came from.

## Check your result

- The number of block IDs per request must equal ⌈input_length / 512⌉ for every record (the script's mismatch count is 0). If not, your block size is wrong.
- Distinct blocks must be fewer than block accesses; their ratio gives the largest possible reuse, which must lie between 0 and 1.
- The time span should be one hour (3,600 s). If you get 3,600,000, you treated millisecond timestamps as seconds.
- A 512-token block at 128 KiB per token is exactly 64 MiB; doubling the KV bytes per token must halve every block count in your budget table.
- The total KV of all distinct blocks (thousands of GiB for an 8B model) must dwarf any single GPU, which is why the next problem asks how much of it is worth caching.

## Worked solution

The finished scripts are the two in Steps 3 and 5. The run below used the trace file downloaded on 2026-12-11 with the commands above; your numbers should match exactly, because the trace is fixed.

```text
requests            23608
time span           3600 s
input tokens        mean 8590, max 125546, total 202791701
block accesses      409356
distinct blocks     183166  (11447.9 GiB of KV at 131072 B/token)
IDs != ceil(len/512) 0
upper bound on block reuse  0.553
most common first block: [(0, 10938), (46, 9203), (74, 3449)]
```

How to read it, step by step:

1. **Volume.** 23,608 requests in one hour is about 6.6 requests per second, with long prompts (mean 8,590 tokens, so about 17.3 blocks per request). This is a long-context workload.
2. **Format check.** Zero mismatches means every record's `hash_ids` length equals ⌈input_length / 512⌉, confirming the 512-token block size the scripts assume.
3. **The ceiling on reuse.** Of 409,356 block accesses, 183,166 are to distinct blocks. Every block's first access is a compulsory miss, so even an infinite cache serves at most 1 − 183,166 / 409,356 = **55.3 percent** of block accesses. (The token hit rate in the next problem tops out slightly higher, at about 57 percent, because hits are always full 512-token blocks while misses include each prompt's partly filled last block.)
4. **Shared roots.** Three first blocks account for 10,938 + 9,203 + 3,449 = 23,590 of 23,608 requests, 99.9 percent. They are most likely shared system prompts or templates. A tiny cache that keeps just these roots already earns hits on nearly every request, a fact that matters for the eviction policies in Lab 3.
5. **Size.** All distinct blocks together would need about 11,448 GiB (11.2 TiB) of KV at 8B-model size. No GPU holds that, so the question becomes which fraction of it is worth keeping.

The budget table (`results/w20/kv_budget.txt`):

```text
one 512-token block = 64.0 MiB at 131072 B/token
entry GPU KV                2.0 GiB  ->        32 blocks
entry host RAM             16.0 GiB  ->       256 blocks
H100 KV                    60.0 GiB  ->       960 blocks
cloud host DRAM           256.0 GiB  ->      4096 blocks
```

The budgets are estimates: 2 GiB of KV on the entry tier after 4.9 GB of weights ([Lesson 20.1](../l01-kv-memory-big-picture/)); half of a 32 GB entry machine's RAM; about 60 GiB on an H100 after 16 GB of BF16 weights and runtime; and 256 GiB as an illustrative share of a cloud host's DRAM. For a smaller model the blocks shrink: Qwen2.5-1.5B-Instruct stores about 28 KiB per token, so one block is 14 MiB and every count grows by a factor of about 4.6.

One honest caveat belongs in your notes. The trace's blocks are counted in tokens and are independent of the model, but the model that served this traffic is far larger than 8B and stores a different number of bytes per token. Converting with 128 KiB per token asks "what if this traffic hit an 8B model", which is the right question for our tiers but not a statement about Kimi's own cache.

Model answers for `notes/w20.md`: 23,608 requests and 183,166 distinct blocks; at most 55.3 percent of block accesses can hit; 32 blocks fit in the entry GPU's KV budget and 256 in 16 GiB of host RAM (replace with your own budgets).

## Common mistakes

- **Running the scripts from the wrong folder.** All paths are relative to `mlsys-testbed/`; run `cd mlsys-testbed` first, or the trace and results paths will not resolve.
- **A truncated download.** A proxy or a dropped connection can leave a partial file whose last line is cut off, and `json.loads` then fails on it. Check `wc -l` (23,608) and re-download if it differs.
- **Mixing GB and GiB.** The scripts use GiB (2³⁰ bytes) throughout. Entering a GB budget as GiB overstates it by 7 percent; state which unit you used in your notes.
- **Assuming the trace's KV size.** The 128 KiB per token is an assumption about your model, not a property of the trace; always pass `--kv-bytes` for the model you actually serve.
- **Skipping the environment record.** Even for a CPU-only analysis, `env/capture.sh` records the Python version and machine; every later comparison depends on it.
