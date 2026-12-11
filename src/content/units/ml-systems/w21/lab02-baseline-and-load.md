---
course: "ml-systems"
week: 21
kind: "lab"
order: 2
title: "Prompt sets, load generator and the baseline"
minutes: 18
summary: "Build a free-form and a copy-heavy prompt set, a closed-loop load generator and a sweep script, and measure the no-speculation baseline at concurrency 1 to 8."
covers:
  - "Two prompt files: free-form questions and grounded copy-heavy tasks"
  - "A standard-library load generator and a one-command sweep script"
  - "A smoke test that the server reports acceptance statistics"
  - "The baseline: per-request and system tokens/s versus concurrency"
needs:
  - "Lab 1's pinned llama.cpp build and the two models"
  - "Entry tier GPU or better, or Apple Silicon; CPU-only path: the 1.7B target with CONCS and MAXTOK reduced as shown"
  - "Python 3.10+ (standard library only for the load generator), curl"
  - "About 60 minutes, most of it waiting for the sweep"
chapters:
  - { t: "0:00", title: "The task: a fair baseline before any speculation" }
  - { t: "1:30", title: "Two prompt sets that differ in how much they copy" }
  - { t: "4:30", title: "The load generator and the sweep script" }
  - { t: "8:30", title: "Smoke test: one request with a draft model" }
  - { t: "11:00", title: "Run the baseline and read it" }
  - { t: "15:30", title: "Common mistakes" }
---

## The problem

Every speedup in this week is a ratio against plain decoding on the same machine, the same prompts and the same concurrency. This problem builds that baseline and the tools the next two problems reuse.

[Lesson 3](../l03-lossless-in-practice/) and [Lesson 6](../l06-drafts-without-a-model/) predicted that acceptance depends on the workload: high where the output copies the input, low on free-form text. So we need two prompt sets that differ in exactly that property.

**Deliverable.**

- <code>bench/specdec/free.txt</code> and <code>bench/specdec/grounded.txt</code>, 20 prompts each.
- <code>bench/specdec/load.py</code> and <code>bench/specdec/sweep.sh</code>.
- Baseline rows (tag <code>none</code>) in <code>results/w21/load.jsonl</code> and the server log <code>results/w21/server-none.log</code>.

**Question to answer:** how do per-request and system tokens/s change from concurrency 1 to 8 without speculation, and does that match a memory-bound decode step?

## Before you start

You need Lab 1's build and models:

```bash
cd mlsys-testbed
B=third_party/llama.cpp/build/bin
ls $B/llama-server models/Qwen3-4B-Q4_K_M.gguf models/Qwen3-0.6B-Q8_0.gguf
mkdir -p bench/specdec results/w21
```

Make sure nothing else listens on port 8080 (<code>curl -s http://127.0.0.1:8080/health</code> should fail).

## Steps

1. Write the prompt generator <code>bench/specdec/make_prompts.py</code> and run it. The free-form set is 20 short open questions. The grounded set asks for summaries with quotes of a paragraph, and rename-only rewrites of a function; both take their text from Python's own standard library, so you download nothing and every learner gets similar prompts. Each prompt is one line, with newlines stored as the two characters <code>\\n</code>.

   ```python
   """Write free.txt and grounded.txt (20 prompts each, one per line).
   Newlines inside a prompt are stored as the two characters \\n; load.py turns them back."""
   import importlib, inspect, os

   HERE = os.path.dirname(os.path.abspath(__file__))

   FREE = [
       "What makes a good name for a variable?",
       "Why do some birds migrate and others do not?",
       "Give three tips for writing a clear email to a busy colleague.",
       "What is the difference between weather and climate?",
       "How would you explain recursion to a ten-year-old?",
       "Suggest a weekend plan for someone who wants to learn to cook.",
       "Why is the sky darker at the zenith than near the horizon at dusk?",
       "What are the pros and cons of working from home?",
       "Write a short poem about a train at night.",
       "How does a refrigerator keep food cold?",
       "What questions should I ask before adopting a dog?",
       "Describe a city you would like to visit and why.",
       "What is a good way to start learning a second language?",
       "Why do bridges have expansion joints?",
       "Invent a board game and describe its rules briefly.",
       "What habits help people sleep better?",
       "Explain why leaves change colour in autumn.",
       "What would you pack for a three-day hiking trip?",
       "How do vaccines train the immune system?",
       "Tell a short story about a robot that learns to paint.",
   ]

   # Grounded prompts copy from text that is already on your machine: Python's own standard library.
   DOCS = ["json", "csv", "heapq", "subprocess", "unittest", "argparse", "sqlite3", "difflib", "string", "calendar"]
   # Small pure-Python functions; a few spares in case your Python build lacks the source of one.
   FUNCS = [("glob", "escape"), ("textwrap", "dedent"), ("shutil", "copyfileobj"),
            ("string", "capwords"), ("fnmatch", "filter"), ("shlex", "quote"),
            ("statistics", "median"), ("difflib", "get_close_matches"),
            ("textwrap", "indent"), ("glob", "has_magic"),
            ("calendar", "isleap"), ("statistics", "mode"), ("shutil", "which")]

   def one_line(text):
       return text.strip().replace("\\", "\\\\").replace("\n", "\\n")

   grounded = []
   for mod in DOCS:
       doc = inspect.getdoc(importlib.import_module(mod)) or ""
       para = " ".join(doc.split("\n\n")[:4]).replace("\n", " ")[:900]
       grounded.append(one_line("Summarise the following text in three sentences, quoting at least "
                                "two phrases from it word for word.\n\n" + para))
   for mod, name in FUNCS:
       if len(grounded) == 20:
           break
       try:
           src = inspect.getsource(getattr(importlib.import_module(mod), name))
       except (OSError, TypeError):
           continue  # implemented in C or source not installed: use the next spare
       grounded.append(one_line(f"Rename the function {name} to {name}_v2. Change nothing else and "
                                "output the complete function.\n\n" + src))

   for fname, lines in (("free.txt", FREE), ("grounded.txt", grounded)):
       with open(os.path.join(HERE, fname), "w") as f:
           f.write("\n".join(lines) + "\n")
       print(fname, len(lines), "prompts, mean", sum(map(len, lines)) // len(lines), "characters")
   ```

   ```bash
   python3 bench/specdec/make_prompts.py
   ```

   <div class="expect">free.txt 20 prompts, mean 48 characters; grounded.txt 20 prompts, mean about 750 characters (the exact mean depends on your Python version, because docstrings change between releases).</div>

2. Write the load generator <code>bench/specdec/load.py</code>. It uses only the standard library. Each of <code>conc</code> worker threads sends 4 requests one after another (a closed loop), at temperature 0 with at most 256 output tokens. It prints one JSON line: system tokens/s (all tokens divided by wall time) and the median per-request tokens/s.

   ```python
   """Closed-loop load generator. Usage: python3 load.py <concurrency> <prompt file> <tag>"""
   import json, os, re, sys, time, threading, urllib.request

   URL = os.environ.get("URL", "http://127.0.0.1:8080/v1/chat/completions")
   MODEL = os.environ.get("MODEL")                # vLLM needs the served model name; llama-server ignores it
   MAXTOK = int(os.environ.get("MAXTOK", 256))   # CPU path: MAXTOK=128
   SUFFIX = " /no_think"   # Qwen3 soft switch: answer directly, no reasoning block. Set to "" for other models.

   def unescape(line):
       # make_prompts.py stored newlines as \n and backslashes as \\
       return re.sub(r"\\(\\|n)", lambda m: "\n" if m.group(1) == "n" else "\\", line)

   def one(prompt, out):
       req_body = {"messages": [{"role": "user", "content": prompt + SUFFIX}],
                   "max_tokens": MAXTOK, "temperature": 0}
       if MODEL: req_body["model"] = MODEL
       body = json.dumps(req_body).encode()
       req = urllib.request.Request(URL, body, {"Content-Type": "application/json"})
       t = time.time()
       r = json.load(urllib.request.urlopen(req, timeout=600))
       out.append((time.time() - t, r["usage"]["completion_tokens"]))

   def worker(prompts, n, out):
       for i in range(n):
           one(prompts[i % len(prompts)], out)

   conc, path, tag = int(sys.argv[1]), sys.argv[2], sys.argv[3]
   prompts = [unescape(l.rstrip("\n")) for l in open(path) if l.strip()]
   out, t0 = [], time.time()
   ths = [threading.Thread(target=worker, args=(prompts[k:] + prompts[:k], 4, out))
          for k in range(conc)]
   for t in ths: t.start()
   for t in ths: t.join()
   wall = time.time() - t0
   rate = sorted(n / s for s, n in out)
   print(json.dumps({"tag": tag, "conc": conc, "file": path,
                     "sys_tok_s": sum(n for _, n in out) / wall,
                     "req_tok_s_p50": rate[len(rate) // 2], "n": len(out)}))
   ```

   <div class="pitfall">The suffix " /no_think" asks Qwen3 to answer without a reasoning block. Without it, every answer starts with free-form reasoning, and even the grounded prompts stop being copy-heavy. If you use another model family, set SUFFIX to an empty string and disable reasoning the way that family documents.</div>

3. Write the sweep script <code>bench/specdec/sweep.sh</code>. It starts one server configuration, waits until <code>/health</code> answers, sends a warm-up, runs both prompt sets at each concurrency, and saves the part of the server log that belongs to each prompt set (for the acceptance statistics in Lab 3). It stops the server when it exits, even on an error.

   ```bash
   #!/usr/bin/env bash
   # One server configuration, both prompt sets, concurrency 1, 2, 4, 8.
   # Usage: bash bench/specdec/sweep.sh <tag> [extra llama-server flags ...]
   # Environment: T=<target gguf> (default Qwen3-4B), CONCS="1 2 4" and MAXTOK=128 for the CPU path.
   set -euo pipefail
   TAG=$1; shift
   B=third_party/llama.cpp/build/bin
   T=${T:-models/Qwen3-4B-Q4_K_M.gguf}
   LOG=results/w21/server-$TAG.log
   "$B/llama-server" -m "$T" -c 16384 -np 8 --port 8080 --metrics "$@" > "$LOG" 2>&1 &
   PID=$!
   trap 'kill $PID 2>/dev/null; wait $PID 2>/dev/null || true' EXIT
   until curl -sf http://127.0.0.1:8080/health > /dev/null; do
     kill -0 $PID 2>/dev/null || { echo "server exited, see $LOG"; exit 1; }
     sleep 1
   done
   python3 bench/specdec/load.py 1 bench/specdec/free.txt warmup > /dev/null   # warm-up, not recorded
   for f in free grounded; do
     n0=$(wc -l < "$LOG")
     for c in ${CONCS:-1 2 4 8}; do
       python3 bench/specdec/load.py $c bench/specdec/$f.txt "$TAG" | tee -a results/w21/load.jsonl
     done
     tail -n +$((n0 + 1)) "$LOG" > "results/w21/accept-$TAG-$f.log"
   done
   ```

   <div class="expect">bash -n bench/specdec/sweep.sh prints nothing (no syntax errors).</div>

4. Smoke test with a draft model before the long runs. Start a server by hand, send one grounded request, and look for the acceptance lines.

   ```bash
   $B/llama-server -m models/Qwen3-4B-Q4_K_M.gguf -c 16384 -np 8 --port 8080 --metrics \
     -md models/Qwen3-0.6B-Q8_0.gguf --spec-type draft-simple --spec-draft-n-max 4 > /tmp/smoke.log 2>&1 &
   until curl -sf http://127.0.0.1:8080/health > /dev/null; do sleep 1; done
   python3 bench/specdec/load.py 1 bench/specdec/grounded.txt smoke
   grep -E "draft acceptance rate|statistics" /tmp/smoke.log | tail -n 5
   kill %1
   ```

   <div class="expect">One JSON line with n equal to 4, then lines such as "draft acceptance rate = 0.70312 (   90 accepted /   128 generated)" (one per request) and a "statistics draft: #calls = ..., #gen drafts = ..., #acc drafts = ..., #gen tokens = ..., #acc tokens = ..." line. If no such lines appear, check the server log for the reason (a refused draft model, a misspelled flag).</div>

5. Run the baseline sweep: no speculation flags at all.

   ```bash
   bash bench/specdec/sweep.sh none
   # CPU-only path:
   # T=models/Qwen3-1.7B-Q4_K_M.gguf CONCS="1 2 4" MAXTOK=128 bash bench/specdec/sweep.sh none
   ```

   <div class="expect">Eight JSON lines (two prompt files times four concurrencies) printed and appended to results/w21/load.jsonl, all with tag "none". On a GPU this takes roughly 10 to 30 minutes; on a CPU much longer.</div>

6. Tabulate the baseline and add it to <code>notes/w21.md</code>.

   ```bash
   python3 -c "import pandas as pd; d=pd.read_json('results/w21/load.jsonl', lines=True); print(d[d.tag=='none'][['file','conc','req_tok_s_p50','sys_tok_s']].round(1).to_string(index=False))"
   ```

   <div class="expect">A table of 8 rows. Per-request tokens/s stays roughly flat (or drops slightly) as concurrency rises, while system tokens/s rises roughly in proportion to concurrency.</div>

## Check your result

- System tokens/s at concurrency 1 should be close to per-request tokens/s at concurrency 1 (one stream). If it is much lower, requests are waiting on something other than decoding (for example a long prefill or a slow client).
- Per-request tokens/s at concurrency 1 must be below the roofline bound from Lab 1: bandwidth divided by the target's file size (about 110 tokens/s for the 4B target on the Entry tier).
- From concurrency 1 to 8, system tokens/s should grow by much more than 2x on a GPU, because 8 decode tokens per step are far below the compute knee ([Lesson 1](../l01-idle-compute-in-decode/) puts it near 50 tokens for a 4.9-bit model on the Entry tier). On a CPU, the growth is smaller.
- Grounded prompts should show somewhat lower per-request tokens/s than free prompts at the same concurrency, because their longer prompts add prefill time to each request.
- The output token counts should be near MAXTOK for most requests. Many very short answers make tokens/s noisy; check a few answers by hand if the numbers jump.

## Worked solution

The three files are complete as given in steps 1 to 3. Here is how they fit together and how to read the baseline.

**How the pieces work.**

1. <code>make_prompts.py</code> builds the free set from a fixed list and the grounded set from <code>inspect.getdoc</code> (module docstrings, first four paragraphs, capped at 900 characters) and <code>inspect.getsource</code> (small pure-Python functions). Functions implemented in C have no Python source, so the script skips them and uses a spare. Newlines become <code>\\n</code> so each prompt is one line; <code>load.py</code>'s <code>unescape</code> reverses this exactly.
2. <code>load.py</code> runs <code>conc</code> threads. Each thread starts at a different prompt (the list is rotated by k), so concurrent requests are different prompts. Per-request tokens/s is completion tokens divided by the request's full latency, including its prefill.
3. <code>sweep.sh</code> owns the server's lifetime. The <code>until curl ... /health</code> loop waits for model loading; the <code>kill -0</code> check fails fast if the server died. The <code>trap</code> stops the server on exit. The <code>wc -l</code> and <code>tail -n +</code> pair cuts the log into one slice per prompt set, so Lab 3 can compute acceptance separately for free and grounded prompts.

**Reading the baseline (derived from the lessons, not measured).** Decode at batch 8 on the Entry tier is still memory-bound: 8 tokens per step against a knee near 50. So each step takes about as long at concurrency 8 as at 1, and:

- per-request tokens/s should be nearly flat from 1 to 8 (a small drop from attention, scheduling and longer prefills interleaving with decodes);
- system tokens/s should be close to concurrency times the concurrency-1 rate, for example 6 to 8 times higher at concurrency 8.

If per-request tokens/s falls sharply with concurrency on a GPU, something else is the bottleneck: the draft offload settings, the CPU feeding the GPU, or prefills stalling decodes ([Week 19](../../w19/)). On the CPU path, decode at batch 8 is much closer to the CPU's compute limit, so expect per-request tokens/s to fall noticeably with concurrency. That already tells you that a CPU has little idle compute for speculation.

**Answer to the question.** Without speculation, a GPU turns concurrency into throughput almost for free, because the decode step is memory-bound. That is exactly the idle compute speculation will compete for in Lab 3: whatever concurrency already uses, speculation cannot use again.

## Common mistakes

- **Measuring while the model is still loading.** The first requests then include load time. Fix: wait for <code>/health</code> and send a warm-up (the script does both).
- **Reasoning blocks in the answers.** A model that thinks before answering generates free-form text even for copy tasks, which hides the difference between the prompt sets. Fix: keep <code>/no_think</code> for Qwen3 and check one answer by hand.
- **Too little context per slot.** With <code>-c 16384 -np 8</code> each slot has 2,048 tokens. A longer prompt plus 256 output tokens fails or is truncated. Fix: keep the generated prompts, or raise <code>-c</code> in proportion.
- **Mixing runs in load.jsonl.** Re-running a configuration appends duplicate rows. Fix: delete the old rows (or the file) before a re-run; the analysis in Lab 4 averages duplicates, which hides a bad run.
- **Changing two variables at once.** Do not change the build, the model files or the machine's power settings between the baseline and Lab 3. Fix: run all four configurations in one session with the same pinned build.
