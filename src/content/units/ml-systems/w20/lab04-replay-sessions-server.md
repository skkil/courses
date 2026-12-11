---
course: "ml-systems"
week: 20
kind: "lab"
order: 4
title: "Replay multi-turn chat sessions against a real server"
minutes: 25
summary: "Replay interleaved multi-turn sessions with a shared system prompt against llama-server (and optionally vLLM) at four cache sizes, recording cached tokens and time to first token per request."
covers:
  - "A deterministic multi-turn session generator that guarantees exact prefix matches"
  - "Sweeping llama-server's host prompt cache with one variable changed at a time"
  - "Optional: the same sweep on vLLM with a fixed KV size and metric snapshots"
needs:
  - "Any tier: CPU, Apple Silicon or GPU, with llama-server built in Week 2 and a small GGUF model"
  - "Optional GPU path: an entry-tier NVIDIA GPU with vLLM installed"
  - "Python 3.10+ (standard library only for this problem)"
  - "About 90 minutes, mostly waiting for runs"
chapters:
  - { t: "0:00", title: "The task: hit rate and TTFT on a real server" }
  - { t: "2:30", title: "A session generator that matches token for token" }
  - { t: "7:00", title: "Smoke test: one server, two sessions" }
  - { t: "10:30", title: "Sweeping --cache-ram: 0, 256, 1024, 4096 MiB" }
  - { t: "16:00", title: "Optional: vLLM with a fixed KV size" }
  - { t: "20:00", title: "What the numbers should look like, derived" }
---

## The problem

Labs 1 to 3 simulated a cache. Now you measure one. [Lesson 20.4](../l04-prefix-caching-basics/) predicted that a prefix hit saves about hit tokens / R_prefill of time to first token (TTFT), and [Lesson 20.6](../l06-radix-trees-and-slots/) described how `llama-server` reuses a slot's last prompt and can restore saved prompt states from a host-memory cache whose size `--cache-ram` sets.

Your task is to replay S = 12 interleaved chat sessions of T = 6 turns each, all starting with the same 600-word system prompt, against `llama-server` with one slot and `--cache-ram` set to 0, 256, 1,024 and 4,096 MiB. Each request asks for one output token, so its latency approximates TTFT. You record, per request, the cached and evaluated prompt tokens and the latency. GPU owners can repeat the sweep on vLLM with prefix caching and four fixed KV sizes.

**Deliverable:** `results/w20/llama_ram{0,256,1024,4096}.jsonl` with one line per request, the server logs, and (optional) `results/w20/vllm_kv*.jsonl` with `.before` and `.after` metric snapshots. Lab 5 analyses them. Server configurations used go to `serving-platform/models/` (Project B). The question for Lab 5: how much do hit rate and TTFT improve with cache size, and does the improvement match the prediction?

## Before you start

You need a `llama-server` binary from [Week 2](../../w02/) and a small GGUF model, such as a 4-bit Qwen2.5-1.5B-Instruct (about 28 KiB of F16 KV per token). Set two variables: `M` is the model file and `B` the directory that contains `llama-server` (for a CMake build this is usually `build/bin`). Check that your build has the flags this lab uses; flag names change between versions.

```bash
cd mlsys-testbed
export M=/path/to/model.gguf
export B=third_party/llama.cpp/build/bin
$B/llama-server --help | grep -E -- "--cache-ram|--parallel|--slot-prompt-similarity|--cache-prompt"
bash env/capture.sh results/w20/env_replay.txt
```

Close other heavy programs: this lab measures latency, and background load adds noise to every TTFT.

## Steps

1. Write `bench/replay_sessions.py`. It builds prompts from deterministic pseudo-random words (the same seed always gives the same words), so a session's turn k + 1 prompt starts with exactly its turn k prompt. Sessions are shuffled so that they interleave, as in real traffic. For `llama-server` it reads `tokens_cached`, `tokens_evaluated` and the `timings` object; for an OpenAI-compatible server it reads the prompt token count.
   ```python
   # bench/replay_sessions.py: interleaved multi-turn sessions with a shared system prompt
   import argparse, json, random, time, urllib.request
   W = "apple river stone cloud green paper light music table window garden yellow market winter planet".split()
   def words(seed, n):                    # deterministic text: the same seed always gives the same words
       r = random.Random(seed); return " ".join(r.choice(W) for _ in range(n))
   def post(url, body):
       req = urllib.request.Request(url, json.dumps(body).encode(), {"Content-Type": "application/json"})
       t0 = time.perf_counter()
       with urllib.request.urlopen(req, timeout=600) as r: out = json.load(r)
       return time.perf_counter() - t0, out
   p = argparse.ArgumentParser(); p.add_argument("--server", default="http://127.0.0.1:8081")
   p.add_argument("--api", choices=["llama", "openai"], default="llama"); p.add_argument("--model", default="")
   for k, v in dict(sessions=12, turns=6, sys_words=600, user_words=60, asst_words=120, seed=0).items():
       p.add_argument("--" + k.replace("_", "-"), type=int, default=v)
   p.add_argument("--tag", default=""); a = p.parse_args()
   system, hist, rng = words("system", a.sys_words), {}, random.Random(a.seed)
   order = [s for s in range(a.sessions) for _ in range(a.turns)]; rng.shuffle(order)
   turn = {}
   for s in order:                        # sessions interleave, as in real traffic
       k = turn.get(s, 0); turn[s] = k + 1
       user = words(f"{s}-{k}-u", a.user_words)
       prompt = system + hist.get(s, "") + " U: " + user + " A:"
       if a.api == "llama":
           dt, out = post(a.server + "/completion", {"prompt": prompt, "n_predict": 1, "cache_prompt": True})
           tm = out.get("timings", {})
           rec = dict(cached=out.get("tokens_cached"), evaluated=out.get("tokens_evaluated"),
                      prompt_n=tm.get("prompt_n"), prompt_ms=tm.get("prompt_ms"))
       else:
           dt, out = post(a.server + "/v1/completions", {"model": a.model, "prompt": prompt, "max_tokens": 1})
           rec = dict(cached=None, evaluated=out["usage"]["prompt_tokens"], prompt_n=None, prompt_ms=None)
       # the assistant's answer is synthetic, so the next turn's prompt is known exactly
       hist[s] = hist.get(s, "") + " U: " + user + " A: " + words(f"{s}-{k}-a", a.asst_words)
       print(json.dumps(dict(tag=a.tag, session=s, turn=k, ttft=round(dt, 4), **rec)), flush=True)
   ```
   <div class="expect">The file saves without output. It needs only the standard library.</div>
2. Smoke-test against one server with the default cache, using two sessions of two turns. Wait for `/health` to return 200 before sending anything; it returns 503 while the model loads.
   ```bash
   $B/llama-server -m $M -c 8192 -np 1 --port 8081 > results/w20/smoke.log 2>&1 & S=$!
   until curl -sf localhost:8081/health > /dev/null; do sleep 1; done
   python3 bench/replay_sessions.py --sessions 2 --turns 2 --tag smoke
   kill $S; wait $S
   ```
   <div class="expect">Four JSON lines. The first has cached 0 and evaluated around 650 to 750 tokens (your tokenizer decides the exact count). The second session's first turn has cached close to the system prompt's length. A session's second turn has cached close to that session's previous prompt length.</div>
   <div class="pitfall">If cached is always 0, prompt caching is off (check that your build reports --cache-prompt as enabled) or the prompts do not match token for token. Do not continue until the smoke test shows reuse.</div>
3. Run the sweep. Only `--cache-ram` changes between runs; the model, context, slot count and workload stay fixed. Each run starts a fresh server, so no cache survives from the previous run.
   ```bash
   for ram in 0 256 1024 4096; do
     $B/llama-server -m $M -c 8192 -np 1 --cache-ram $ram --port 8081 > results/w20/llama_ram$ram.log 2>&1 & S=$!
     until curl -sf localhost:8081/health > /dev/null; do sleep 1; done
     python3 bench/replay_sessions.py --tag ram$ram | tee results/w20/llama_ram$ram.jsonl
     kill $S; wait $S
   done
   ```
   <div class="expect">Four files of 72 lines each. With 0 MiB, cached is usually just the system prompt (the previous request in the slot belongs to another session). With larger caches, more requests show cached values close to the full previous prompt of the same session, and their ttft drops.</div>
4. Optional, GPU: run the same workload on vLLM with prefix caching on and the KV cache fixed at 128 MiB, 256 MiB, 512 MiB and 1 GiB with `--kv-cache-memory-bytes` (check the flag with `vllm serve --help` in your version). Snapshot the Prometheus metrics before and after each replay; the prefix-cache counters (queries and hits, in tokens) give the hit rate. `--max-model-len 4096` keeps one maximum-length sequence (4,096 × 28 KiB = 112 MiB) within the smallest KV size, which vLLM checks at startup.
   ```bash
   MOD=Qwen/Qwen2.5-1.5B-Instruct
   for kv in 134217728 268435456 536870912 1073741824; do
     vllm serve $MOD --max-model-len 4096 --enable-prefix-caching --kv-cache-memory-bytes $kv --port 8000 \
       > results/w20/vllm_kv$kv.log 2>&1 & S=$!
     until curl -sf localhost:8000/health > /dev/null; do sleep 2; done
     curl -s localhost:8000/metrics | grep -i prefix_cache > results/w20/vllm_kv$kv.before
     python3 bench/replay_sessions.py --api openai --server http://127.0.0.1:8000 --model $MOD --tag kv$kv \
       | tee results/w20/vllm_kv$kv.jsonl
     curl -s localhost:8000/metrics | grep -i prefix_cache > results/w20/vllm_kv$kv.after
     kill $S; wait $S
   done
   ```
   <div class="expect">Four jsonl files of 72 lines and two snapshots per size. The .after files show larger query and hit counters than the .before files; the hit counter grows more at larger KV sizes.</div>
5. Record the server configurations you used (model file, flags, version from the startup log) in `serving-platform/models/w20-prefix-cache.md`, and take a first look at the llama-server results:
   ```bash
   for f in results/w20/llama_ram*.jsonl; do
     python3 -c "
   import json, sys
   rows = [json.loads(l) for l in open(sys.argv[1])]
   c = sum(r['cached'] for r in rows); e = sum(r['evaluated'] for r in rows)
   print(sys.argv[1], 'token hit rate', round(c / e, 3), 'mean ttft', round(sum(r['ttft'] for r in rows) / len(rows), 3))
   " $f
   done
   ```
   <div class="expect">One line per cache size; the token hit rate rises with --cache-ram and the mean TTFT falls.</div>

## Check your result

- `cached` can never exceed `evaluated` for any request, and turn 0 of the very first request must have `cached` = 0.
- With `--cache-ram 0` the token hit rate should sit near the share of tokens that are the shared system prompt reused from the previous request (derived below: about 0.58 if one word is one token).
- No run may exceed the perfect-cache hit rate (derived below: about 0.85).
- Within a run, requests with larger `evaluated − cached` must have larger `ttft`; if not, something other than prefill (a loading model, another program) dominates latency.
- The hit rate must not fall as `--cache-ram` grows. If it does, compare the server logs: a run whose model was still loading, or a different build, breaks the one-variable rule.

## Worked solution

The finished code and commands are in Steps 1 to 5. We could not run `llama-server` or vLLM while writing this lab, so the numbers below are **derived** from the workload's construction and the lessons' models, not measured. Use them to judge your own results.

**What the workload contains.** Counting words (a proxy for tokens: each of the 15 words is usually one token, and "U:" and "A:" are one or two):

1. Turn k's prompt is 600 (system) + 182k (earlier turns: "U:", 60 user words, "A:", 120 answer words) + 62 (the new question) words: 662, 844, 1,026, 1,208, 1,390 and 1,572 words for k = 0 to 5. Mean 1,117, total 80,424 over 72 requests.
2. **Slot only (`--cache-ram 0`).** The one slot holds the previous request, almost always another session's, so the reusable prefix is the 600-word system prompt (plus, occasionally, the same session's history when its turns happen back to back). Replaying the exact request order in Python gives a token hit rate of **0.580**.
3. **Perfect cache.** Every request reuses its own session's previous prompt (or the system prompt for turn 0), and evaluates only the 120 answer words and the new 62-word question. Replaying the order gives **0.848**.

**How much cache each server needs.** `llama-server`'s host cache stores whole prompt states, one per saved prompt. Keeping the latest state of every live session needs, at the peak of this replay, 18,864 tokens. vLLM shares blocks, so it needs only the distinct tokens: 600 + 12 × 972 = 12,264 tokens.

| KV per token | Example model | One state of 1,572 tokens | All live states (llama-server) | All distinct tokens (vLLM) |
|---|---|---|---|---|
| 12 KiB | Qwen2.5-0.5B, F16 KV | 18 MiB | 221 MiB | 144 MiB |
| 28 KiB | Qwen2.5-1.5B, F16 KV | 43 MiB | 516 MiB | 335 MiB |
| 128 KiB | 8B Llama-style, F16 KV | 197 MiB | 2,358 MiB | 1,533 MiB |

**Expected shape, for a 28 KiB/token model.**

- `--cache-ram 0`: token hit rate about 0.58; median TTFT rises steadily with the turn number, because every request re-evaluates its whole history after the system prompt (182k + 62 words at turn k).
- 256 MiB: room for about 6 of the largest live states, fewer than the 12 sessions, so a partial gain: a hit rate between 0.58 and 0.85.
- 1,024 and 4,096 MiB: everything fits, so the hit rate approaches 0.85, and TTFT stays low and nearly flat across turns because each turn evaluates only about 184 new tokens.

For an 8B model, shift everything one step: 1,024 MiB is the partial case and only 4,096 MiB holds everything. For vLLM with the 1.5B model, 128 MiB (about 4,680 tokens) is partial and 512 MiB (about 18,700 tokens) already holds all 12,264 distinct tokens; vLLM caches only full 16-token blocks, so its ceiling sits slightly below 0.85.

**If your results differ.** A higher hit rate at 0 MiB than 0.58 suggests the slot is matching more than expected (sessions back to back), or that your build saves idle slots differently; read the server log. A ceiling well below 0.85 at 4,096 MiB suggests tokenisation breaks the match at the " A:" boundary between turns; check with `tokens_cached` on one session that the cached count equals the previous prompt's token count. If TTFT falls less than the hit rate suggests, Lab 5 shows how to separate prefill from fixed per-request overhead.

## Common mistakes

- **Sending requests before the model is loaded.** A fixed `sleep` is either too short (the first requests fail or wait) or wastes time; poll `/health` until it returns 200, as the loop does.
- **Changing two variables.** Changing the slot count, context size or model between runs makes the cache-size comparison meaningless; only `--cache-ram` (or `--kv-cache-memory-bytes`) may change.
- **Reusing a server between runs.** A server left running keeps its cache, so the next run starts warm; each run must start a fresh process.
- **Non-deterministic prompts.** Using real random text, timestamps or a different seed per turn breaks exact prefix matches, and the hit rate collapses to the system prompt.
- **A context too small for the last turns.** With `-c` below the longest prompt plus one token the server truncates or rejects requests; 8,192 tokens leaves ample room for the roughly 1,600-token prompts here.
- **vLLM refusing to start at small KV sizes.** vLLM checks that one maximum-length sequence fits in the KV cache; with the default or a large `--max-model-len`, 128 MiB is too small. Keep `--max-model-len 4096` for this sweep.
