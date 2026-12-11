---
course: "ml-systems"
week: 19
kind: "lab"
order: 4
title: "Measure vLLM under load at two token budgets"
minutes: 28
summary: "Run vLLM on an entry-tier GPU under open-loop load at four request rates, then cut the per-step token budget from 2,048 to 512 tokens, and check whether TTFT and TPOT move the way the simulator predicts."
covers:
  - "An open-loop streaming client that measures TTFT, TPOT and the largest gap"
  - "Running vLLM with one variable changed at a time and an environment record"
  - "Sampling the engine's running, waiting and preemption counters"
  - "Comparing measured direction of change with simulator predictions"
needs:
  - "GPU path: an entry-tier NVIDIA GPU (8 GB) on Linux, with a fresh Python virtual environment for vLLM"
  - "CPU path (any machine): the llama.cpp build from Week 2 and llama-server"
  - "Labs 19.1 to 19.3 (simulator, trace tools, calibration)"
  - "About 90 minutes, most of it waiting for runs"
chapters:
  - { t: "0:00", title: "The task: does the simulator predict a real engine" }
  - { t: "2:30", title: "Installing and starting vLLM, one variable at a time" }
  - { t: "6:00", title: "An open-loop client, line by line" }
  - { t: "11:30", title: "Baseline: four rates at a 2,048-token budget" }
  - { t: "16:30", title: "The 512-token budget and the comparison table" }
  - { t: "21:00", title: "Predictions versus measurements" }
  - { t: "25:30", title: "Common mistakes and the CPU path" }
---

## The problem

A simulator earns trust only by predicting a real engine. In this problem you run vLLM under the same kind of load you simulated and change **one** scheduling knob, the per-step token budget `--max-num-batched-tokens` ([Lesson 19.3](../l03-chunked-prefill/), [Lesson 19.4](../l04-vllm-v1-scheduler/)), from 2,048 to 512 tokens. Then you check whether TTFT, TPOT and the largest inter-token gap moved the way the simulator said they would.

**This problem needs a GPU** (entry tier, 8 GB, Linux) for the vLLM path. Without one, follow the **CPU path** at the end of the Steps: the same client against `llama-server`, where the logical batch size `-b` plays the role of the token budget.

**Setup used throughout.**

| Item | Value |
|---|---|
| Model | Qwen2.5-1.5B-Instruct in BF16 (about 3.1 GB of weights) |
| Prefix caching | off, so that cache hits do not confound the comparison |
| Load | open-loop Poisson arrivals, 400 requests per run, 1,024 random prompt tokens and exactly 256 output tokens each |
| Rates | 2, 4, 8 and 16 requests/s |
| Variable | `--max-num-batched-tokens` 2,048, then 512 |

**Deliverables.** `results/w19/env_vllm.txt`, the server logs, the client files `results/w19/vllm_b2048_r*.jsonl` and `vllm_b512_r*.jsonl`, metrics samples, `results/w19/vllm_table.csv`, and in `notes/w19.md` the comparison asked for below.

**Question to answer.** When you cut the token budget from 2,048 to 512 tokens, how do TTFT and TPOT move at each rate, and did the simulator predict the direction of each change?

## Before you start

Finish Labs [19.1](../lab01-calibrate-and-trace/) to [19.3](../lab03-simulate-policies/). Check that the GPU is free and record the environment.

```bash
cd mlsys-testbed
nvidia-smi --query-gpu=name,memory.used,memory.total --format=csv
bash env/capture.sh results/w19/env_vllm.txt
```

Install vLLM in a **fresh** virtual environment, separate from the analysis environment, and pin the release you used in [Week 7](../../w07/). Record the version.

```bash
python3 -m venv .venv-vllm && . .venv-vllm/bin/activate
pip install vllm==0.35.0                 # the Week 7 pin; use yours
python -c "import vllm; print(vllm.__version__)" | tee -a results/w19/env_vllm.txt
vllm serve --help > results/w19/vllm_help.txt
grep -E "max-num-batched-tokens|enable-prefix-caching|scheduling-policy" results/w19/vllm_help.txt
```

The last command must show all three flags. If a name differs in your version, use the name your `--help` shows everywhere below.

## Steps

1. Write the open-loop client. **Open loop** means requests are sent on a fixed random schedule whatever the server does, as real users do ([Week 10](../../w10/)); a closed-loop client that waits for each answer would hide the queue. The client sends each prompt as a list of random token IDs (so its length is exact), forces the output length with `ignore_eos`, streams the answer, and records TTFT, the time of the last token, the largest gap between chunks and the server's token count. It also labels 30 percent of requests as class 1 (batch) and the rest as class 0 (interactive); the label is sent to the server only with `--send-priority`, which Lab 19.5 uses. It needs only the Python standard library.

   ```python
   # bench/openloop.py : open-loop streaming load generator for an OpenAI-compatible /v1/completions server
   # Standard library only. Each request is a thread started at its Poisson arrival time.
   import argparse, http.client, json, random, threading, time, urllib.parse

   p = argparse.ArgumentParser()
   p.add_argument("--url", default="http://127.0.0.1:8000")
   p.add_argument("--model", default="Qwen/Qwen2.5-1.5B-Instruct")
   p.add_argument("--rate", type=float, default=2.0)          # mean requests per second (Poisson arrivals)
   p.add_argument("--n", type=int, default=400)               # number of requests
   p.add_argument("--input-len", type=int, default=1024)      # prompt tokens (random token IDs)
   p.add_argument("--output-len", type=int, default=256)      # tokens to generate (ignore_eos forces the length)
   p.add_argument("--priority-frac", type=float, default=0.3) # fraction labelled class 1 (batch); the rest are class 0
   p.add_argument("--send-priority", action="store_true")     # send the class as vLLM's priority field
   p.add_argument("--seed", type=int, default=0)
   p.add_argument("--out", required=True)                     # one JSON line per request
   a = p.parse_args()
   u = urllib.parse.urlparse(a.url)
   rng = random.Random(a.seed)
   results, lock = [], threading.Lock()


   def one(i, t_sched, prio):
       body = {"model": a.model, "prompt": ids[i],
               "max_tokens": a.output_len, "ignore_eos": True, "temperature": 0.0, "stream": True,
               "stream_options": {"include_usage": True}}
       if a.send_priority:
           body["priority"] = prio                            # vLLM: lower value is served first
       rec = dict(i=i, prio=prio, sched=t_sched, ttft=None, last=None, e2e=None, chunks=0, max_gap=0.0,
                  completion_tokens=None, error=None)
       t0 = time.perf_counter()
       try:
           c = http.client.HTTPConnection(u.hostname, u.port, timeout=600)
           c.request("POST", "/v1/completions", json.dumps(body), {"Content-Type": "application/json"})
           r = c.getresponse()
           if r.status != 200:
               raise RuntimeError(f"HTTP {r.status}: {r.read()[:200]!r}")
           last = None
           for raw in r:                                      # one SSE line at a time
               line = raw.decode().strip()
               if not line.startswith("data:"):
                   continue
               data = line[5:].strip()
               if data == "[DONE]":
                   break
               chunk = json.loads(data)
               if chunk.get("usage"):
                   rec["completion_tokens"] = chunk["usage"].get("completion_tokens")
               if any(ch.get("text") for ch in chunk.get("choices", [])):
                   now = time.perf_counter()
                   if rec["ttft"] is None:
                       rec["ttft"] = now - t0
                   else:
                       rec["max_gap"] = max(rec["max_gap"], now - last)
                   last = now; rec["last"] = now - t0; rec["chunks"] += 1
           rec["e2e"] = time.perf_counter() - t0
           c.close()
       except Exception as e:                                 # keep going; errors are counted in the summary
           rec["error"] = str(e)
       with lock:
           results.append(rec)


   ids = [[rng.randint(1000, 20000) for _ in range(a.input_len)] for _ in range(a.n)]
   prios = [int(rng.random() < a.priority_frac) for _ in range(a.n)]
   threads, start, t = [], time.perf_counter(), 0.0
   for i in range(a.n):
       t += rng.expovariate(a.rate)                           # open loop: send on schedule, never wait for answers
       time.sleep(max(0.0, start + t - time.perf_counter()))
       th = threading.Thread(target=one, args=(i, t, prios[i])); th.start(); threads.append(th)
   for th in threads:
       th.join()
   with open(a.out, "w") as f:
       for rec in sorted(results, key=lambda r: r["i"]):
           f.write(json.dumps(rec) + "\n")


   def pct(xs, q):
       xs = sorted(xs)
       return xs[min(len(xs) - 1, int(q * len(xs)))] if xs else float("nan")


   ok = [r for r in results if r["error"] is None and r["ttft"] is not None]
   print(f"rate {a.rate}: {len(ok)}/{a.n} ok, wall {time.perf_counter() - start:.1f} s")
   for cls in sorted(set(r["prio"] for r in ok)):
       g = [r for r in ok if r["prio"] == cls]
       tpot = [(r["last"] - r["ttft"]) / max((r["completion_tokens"] or r["chunks"]) - 1, 1) for r in g]
       print(f"  priority {cls}: n={len(g)} TTFT p50 {pct([r['ttft'] for r in g], .5):.3f} s "
             f"p99 {pct([r['ttft'] for r in g], .99):.3f} s | TPOT p50 {pct(tpot, .5)*1e3:.1f} ms "
             f"p99 {pct(tpot, .99)*1e3:.1f} ms | max gap p99 {pct([r['max_gap'] for r in g], .99)*1e3:.0f} ms | "
             f"tokens/request {sum((r['completion_tokens'] or r['chunks']) for r in g) / len(g):.0f}")
   ```

   <div class="expect">python bench/openloop.py --help lists --url, --model, --rate, --n, --input-len, --output-len, --priority-frac, --send-priority, --seed and --out.</div>

2. Start vLLM with the baseline budget, wait until it answers, and find the KV-cache size in its log. Write the log to a file: you need it for the simulator prediction.

   ```bash
   M=Qwen/Qwen2.5-1.5B-Instruct
   vllm serve $M --max-model-len 4096 --no-enable-prefix-caching --max-num-batched-tokens 2048 \
     --port 8000 > results/w19/vllm_b2048.log 2>&1 & S=$!
   until curl -sf localhost:8000/health > /dev/null; do sleep 2; done
   grep -iE "kv cache|max_num_batched_tokens" results/w19/vllm_b2048.log | head
   ```

   <div class="expect">The loop ends after the model loads (tens of seconds to a few minutes the first time, because the weights are downloaded). The log names the KV-cache size in tokens; with 8 GB and this model expect tens of thousands of tokens.</div>

3. Warm up, then cross-check the client against vLLM's own load generator at one rate. Two tools that measure TTFT differently will not agree exactly, but they should agree within about 20 percent; if not, one of them is measuring something else.

   ```bash
   python bench/openloop.py --rate 1 --n 8 --output-len 16 --out /tmp/warmup.jsonl
   vllm bench serve --model $M --dataset-name random --random-input-len 1024 --random-output-len 256 \
     --num-prompts 400 --request-rate 2 --save-result --result-dir results/w19 --result-filename benchserve_r2.json
   python bench/openloop.py --rate 2 --out results/w19/vllm_b2048_r2.jsonl
   ```

   <div class="expect">vllm bench serve prints mean, median and p99 TTFT and TPOT; the client prints one summary line per class (0 and 1), each with tokens/request 256; FCFS serves the two classes alike. The two median TTFTs are within about 20 percent of each other.</div>

4. Run the baseline at all four rates while sampling the engine's counters twice a second. `num_requests_running` and `num_requests_waiting` show where requests are, and the preemption counter shows memory pressure ([Lesson 19.6](../l06-preemption-recompute-swap/)).

   ```bash
   TAG=b2048
   for r in 2 4 8 16; do
     ( while sleep 0.5; do curl -s localhost:8000/metrics | grep -E "num_requests_(running|waiting)|preempt" \
         | sed "s/^/$(date +%s.%N) /"; done ) > results/w19/vllm_${TAG}_r$r.metrics & P=$!
     python bench/openloop.py --rate $r --out results/w19/vllm_${TAG}_r$r.jsonl
     kill $P
   done
   kill $S; wait $S
   ```

   <div class="expect">Four pairs of summary lines. At 2 and 4 requests/s TTFT stays well under a second; at 8 and 16 the run takes much longer than its arrival window and p99 TTFT reaches tens of seconds. The metrics files show num_requests_waiting rising during the overloaded runs.</div>

5. Change one variable: restart with a 512-token budget and repeat Step 4 with a new tag. Nothing else changes.

   ```bash
   vllm serve $M --max-model-len 4096 --no-enable-prefix-caching --max-num-batched-tokens 512 \
     --port 8000 > results/w19/vllm_b512.log 2>&1 & S=$!
   until curl -sf localhost:8000/health > /dev/null; do sleep 2; done
   python bench/openloop.py --rate 1 --n 8 --output-len 16 --out /tmp/warmup.jsonl
   TAG=b512
   for r in 2 4 8 16; do
     ( while sleep 0.5; do curl -s localhost:8000/metrics | grep -E "num_requests_(running|waiting)|preempt" \
         | sed "s/^/$(date +%s.%N) /"; done ) > results/w19/vllm_${TAG}_r$r.metrics & P=$!
     python bench/openloop.py --rate $r --out results/w19/vllm_${TAG}_r$r.jsonl
     kill $P
   done
   kill $S; wait $S
   ```

   <div class="expect">Four more pairs of summary lines. Compared with the baseline at the same rate, the largest gap should be smaller and TTFT a little larger at 2 and 4 requests/s.</div>

6. Ask the simulator for its prediction with matching inputs. Use the trace generator for a Poisson trace with fixed lengths, entry-tier estimates for this 1.5B model (weights 3.1 GB, so 3.1 / 272 ≈ 11.4 ms per decode step; about 3 GFLOP per token at 22.5 TFLOPS gives about 7,500 prompt tokens/s; KV is 28 layers × 2 KV heads × 128 × 2 × 2 bytes = 28,672 bytes per token), and the KV-cache size from your log in place of 100000.

   ```bash
   . .venv/bin/activate
   python bench/make_trace.py traces/rand1024.csv --n 400 --burst 1 --sigma 0 --prompt-median 1024 --output-median 256
   V="--n 400 --rates 2,4,8,16 --pp-tps 7500 --tg-ms 11.4 --w-bytes 3.1e9 --kv-bytes 28672 --kv-tokens 100000"
   for b in 2048 512; do python bench/sched_sim.py traces/rand1024.csv $V --budget $b; done | tee results/w19/pred_budget.jsonl
   ```

   <div class="expect">Eight JSON lines: four rates at each budget.</div>

7. Build the comparison table from the client files.

   ```python
   # analysis/serve_table.py : one table row per (run, rate, priority class) from bench/openloop.py outputs
   import glob, json, re, sys
   import pandas as pd

   prefix = sys.argv[1] if len(sys.argv) > 1 else "results/w19/vllm"
   rows = []
   for f in sorted(glob.glob(f"{prefix}_*_r*.jsonl")):
       run, rate = re.match(rf"{re.escape(prefix)}_(.+)_r([\d.]+)\.jsonl$", f).groups()
       df = pd.DataFrame([json.loads(l) for l in open(f)])
       ok = df[df.error.isna() & df.ttft.notna()].copy()
       ok["tokens"] = ok.completion_tokens.fillna(ok.chunks)
       ok["tpot"] = (ok["last"] - ok.ttft) / (ok.tokens - 1).clip(lower=1)
       for cls, g in [("all", ok)] + [(str(c), g) for c, g in ok.groupby("prio")]:
           rows.append(dict(run=run, rate=float(rate), prio=cls, n=len(g), errors=len(df) - len(ok),
                            ttft_p50=g.ttft.quantile(.5), ttft_p99=g.ttft.quantile(.99),
                            tpot_p50_ms=1e3 * g.tpot.quantile(.5), tpot_p99_ms=1e3 * g.tpot.quantile(.99),
                            gap_p99_ms=1e3 * g.max_gap.quantile(.99)))
   t = pd.DataFrame(rows).sort_values(["run", "rate", "prio"])
   print(t.round(3).to_string(index=False))
   t.to_csv(f"{prefix}_table.csv", index=False)
   ```

   ```bash
   python analysis/serve_table.py results/w19/vllm
   ```

   <div class="expect">Three rows per budget and rate (prio all, 0 and 1), with TTFT p50 and p99 in seconds and TPOT and gap in milliseconds; results/w19/vllm_table.csv is written. Compare the budgets on the all rows.</div>

8. **CPU path (no GPU).** Use `llama-server` from your pinned build with Qwen2.5-0.5B-Instruct (the [Week 7](../../w07/) command) and shorter requests. First compute your rates: run `llama-bench -p 512 -n 0` on this model, and take λ = prompt tokens/s / (512 + 64) as the ceiling; use 0.25, 0.5, 0.75 and 1.0 times λ. The budget analogue is the logical batch `-b`, the most tokens the server puts into one forward call.

   ```bash
   for B in 2048 256; do
     CUDA_VISIBLE_DEVICES="" "$LLAMA_BIN/llama-server" -hf Qwen/Qwen2.5-0.5B-Instruct-GGUF:Q4_K_M \
       --host 127.0.0.1 --port 8081 -np 8 -c 16384 --metrics -b $B -ub $((B < 512 ? B : 512)) \
       > results/w19/lcpp_b$B.log 2>&1 & S=$!
     until curl -sf localhost:8081/health > /dev/null; do sleep 2; done
     for r in $RATES_CPU; do              # e.g. RATES_CPU="0.2 0.4 0.6 0.8" from your lambda
       python bench/openloop.py --url http://127.0.0.1:8081 --model qwen --input-len 512 --output-len 64 \
         --n 100 --rate $r --out results/w19/lcpp_b${B}_r$r.jsonl
     done
     kill $S; wait $S
   done
   python analysis/serve_table.py results/w19/lcpp
   ```

   <div class="expect">The same kind of table, with prefix lcpp. With 8 slots and -c 16384 each slot holds 2,048 tokens, enough for 512 + 64. tokens/request should read 64; if it is lower, the server stopped at an end-of-sequence token, and TPOT is still computed from the real count.</div>

## Check your result

- `tokens/request` must be 256 (vLLM) or 64 (CPU path) in every run. If not, `ignore_eos` was not honoured and runs are not comparable.
- At the lowest rate, TTFT p50 should be close to one prefill of 1,024 tokens plus overhead: tens to a couple of hundred milliseconds on the entry tier. Several seconds means the GPU was not used or another process held it.
- p99 TTFT must rise with the request rate within each budget. If it does not, the client was not open loop (check that it sends on schedule) or the runs were too short.
- The run at 16 requests/s must be overloaded on the entry tier: the paper ceiling is about 7,500 / (1,024 + 256) ≈ 5.9 requests/s. The metrics files should show the waiting queue growing.
- Cutting the budget to 512 should not change TTFT p50 by more than tens of percent at low load (the 1,024-token prompt then needs 2 or 3 steps instead of 1), while the p99 gap should drop.

## Worked solution

The complete code is `bench/openloop.py` (Step 1) and `analysis/serve_table.py` (Step 7); the complete commands are Steps 2 to 7. We tested the client and the table script against a local mock server that streams one token every 20 ms (they reported TPOT p50 of 20.2 ms and the forced token counts), but **we could not run vLLM on a GPU for this course page**. What follows is the **simulator's prediction** for this setup, from Step 6 with 100,000 KV tokens, and how to read each outcome you may see. It is derived, not measured.

**Predicted (simulated) results.**

| Rate (req/s) | TTFT p50, budget 2,048 | TTFT p50, budget 512 | TPOT p99, 2,048 | TPOT p99, 512 | gap p99, 2,048 | gap p99, 512 |
|---|---|---|---|---|---|---|
| 2 | 0.150 s | 0.168 s | 26 ms | 24 ms | 275 ms | 70 ms |
| 4 | 0.200 s | 0.255 s | 50 ms | 40 ms | 275 ms | 70 ms |
| 8 | 15.6 s | 11.3 s | 84 ms | 60 ms | 5.1 s | 75 ms |
| 16 | 28.3 s | 24.0 s | 85 ms | 62 ms | 5.4 s | 517 ms |

**How to read the prediction, step by step.**

1. **The ceilings.** N&#42; = 7,500 × 0.0114 ≈ 86 tokens. A 2,048-token step takes about 2 ms + 2,048 / 7,500 s ≈ 275 ms and a 512-token step about 70 ms, which is exactly the predicted p99 gap at low load: the worst gap is one full step. The compute ceiling is about 5.9 requests/s, so 8 and 16 are overloaded.
2. **Below the ceiling (2 and 4 requests/s).** The smaller budget cuts the p99 gap by about 4 times (275 to 70 ms) and p99 TPOT by 8 to 20 percent, and raises TTFT p50 by 12 to 28 percent, because each 1,024-token prompt now needs 3 steps instead of 1. This is the trade of [Lesson 19.3](../l03-chunked-prefill/).
3. **Above the ceiling (8 and 16).** Both budgets fail; TTFT is queueing. The model predicts that the large budget suffers more preemptions and multi-second stalls, because large steps let many prompts in at once and the KV cache fills.

**Interpreting what you measure.**

- **Same direction, smaller size.** Most likely. Real steps cost more than the model says (attention over the KV, sampling, CPU scheduling time), so gaps are larger than predicted, but cutting the budget should still cut the gap and slightly raise TTFT. Record the ratio of measured to predicted step time: it is your calibration factor for Week 38.
- **The budget changes nothing at 2 requests/s.** Check the log line for `max_num_batched_tokens`: the flag may not have taken effect. Then check prompt lengths: a prompt shorter than both budgets fits in one step either way.
- **TTFT rises a lot with the small budget even at low load.** CUDA graphs ([Week 18](../../w18/)) are captured for decode batch sizes; mixed steps with prefill chunks may run outside them, so the fixed cost c per step is larger than 2 ms. Three steps then cost much more than one. Name this simplification in your notes.
- **Preemptions at 8 to 16 requests/s with the 2,048 budget but not with 512.** This matches the prediction; vLLM admits a whole prompt only if it fits (`scheduler_reserve_full_isl`), but decoding requests still grow.

**Answer to the question (the form your answer should take).** "Cutting the budget from 2,048 to 512 tokens cut p99 gap from X to Y ms and p99 TPOT from A to B ms below the ceiling, and raised TTFT p50 by Z percent. The simulator predicted a 4× gap reduction and a 12 to 28 percent TTFT increase; the direction held for every metric below the ceiling, the size differed by a factor F because of [named simplification]." Fill X, Y, A, B, Z and F from `vllm_table.csv` and `pred_budget.jsonl`.

## Common mistakes

- **Changing two variables at once.** For example, restarting with a new budget and forgetting `--no-enable-prefix-caching`. Copy the start command and change only the budget.
- **Measuring before the server is warm.** The first requests trigger CUDA graph capture and memory allocation. Always send the warm-up requests of Step 3 after each restart.
- **Starting the load while the server is still loading.** A request that fails with a connection error is recorded as an error, not as a slow request; check the `ok` count in each summary line, and wait for `/health` as in Step 2.
- **A closed-loop client.** Tools that keep a fixed number of requests in flight never overload the server, so they hide the knee. `openloop.py` sends on schedule even when the server is slow.
- **Running the GPU's display or another job at the same time.** Anything else on the GPU steals memory and time. Check `nvidia-smi` before each configuration and note it in the environment record.
