---
course: "ml-systems"
week: 20
kind: "lab"
order: 5
title: "Measured TTFT savings against the prediction"
minutes: 20
summary: "Turn the replay logs into token hit rates, TTFT by turn and a test of the prediction TTFT saved ≈ hit tokens / R_prefill, then write the week's conclusions."
covers:
  - "Fitting R_prefill and a fixed overhead from your own requests"
  - "Comparing measured and predicted TTFT savings at each cache size"
  - "Plotting hit rate against cache size and TTFT by turn"
  - "Writing the week's findings, including a prompt-layout rule for Project B"
needs:
  - "Any machine with Python 3.10+ and matplotlib (CPU only)"
  - "Lab 4's replay files (llama-server, and optionally vLLM) and Lab 2 and 3's plot"
  - "About 45 minutes"
chapters:
  - { t: "0:00", title: "The question: does hit tokens / R_prefill hold?" }
  - { t: "2:00", title: "Fitting a prefill rate from your own requests" }
  - { t: "6:00", title: "The report: hit rate, TTFT, measured and predicted savings" }
  - { t: "10:00", title: "The optional vLLM path" }
  - { t: "13:00", title: "Explaining a gap: four usual causes" }
  - { t: "16:00", title: "Writing notes/w20.md" }
---

## The problem

[Lesson 20.4](../l04-prefix-caching-basics/) predicted that each cached token saves 1 / R_prefill seconds of time to first token. [Lab 4](../lab04-replay-sessions-server/) produced, for every request at every cache size, the cached tokens, the evaluated tokens and the latency. Now you test the prediction with your own numbers and write the week's conclusions.

Your task:

1. Estimate your server's prefill rate R_prefill and a fixed per-request overhead by fitting TTFT against the number of newly computed tokens.
2. For each cache size, compare the **measured** TTFT saving (relative to the smallest cache) with the **predicted** saving, (hit-rate gain × mean prompt tokens) / R_prefill.
3. Plot (b) token hit rate against cache size and (c) median TTFT by turn for each cache size. Plot (a), the Mooncake curve, came from Labs 2 and 3.
4. Answer the remaining questions in `notes/w20.md`.

**Deliverable:** `results/w20/replay_report.txt`, `results/w20/replay.png`, and `notes/w20.md` completed with: (3) your measured token hit rate and TTFT reduction compared with the prediction, using your own prefill rate; (4) one sentence on what this implies for Project B's prompt layout. The week is done when the simulated curve and the measured hit rates are plotted with environment records, and your TTFT reduction is within about 30 percent of the prediction or the gap is explained.

## Before you start

You need Lab 4's files and matplotlib.

```bash
cd mlsys-testbed
ls results/w20/llama_ram*.jsonl results/w20/env_replay.txt
ls results/w20/mooncake_curve.png           # plot (a) from Labs 2 and 3
```

## Steps

1. Write `analysis/replay_report.py`. It fits ttft = t0 + new_tokens / R over every request that reports cached tokens, cross-checks R with the server's own `timings`, prints one row per cache size, and draws plots (b) and (c). For runs without per-request cached tokens (vLLM), you pass the hit rate with `--hit` and the prefill rate with `--rate`.
   ```python
   # analysis/replay_report.py: token hit rate, TTFT by turn, and the hit tokens / R_prefill prediction
   import argparse, glob, json, re, statistics as st
   import matplotlib; matplotlib.use("Agg")
   import matplotlib.pyplot as plt
   p = argparse.ArgumentParser(); p.add_argument("pattern")    # e.g. "results/w20/llama_ram*.jsonl"
   p.add_argument("--rate", type=float, default=0)              # R_prefill in tokens/s; 0 = fit it from the data
   p.add_argument("--hit", action="append", default=[])         # SIZE=RATE, for runs without tokens_cached (vLLM)
   p.add_argument("--out", default="results/w20/replay")
   a = p.parse_args()
   runs = {}
   for f in glob.glob(a.pattern):
       rows = [json.loads(l) for l in open(f)]
       runs[int(re.findall(r"(\d+)", rows[0]["tag"])[-1])] = rows   # the number in the tag is the cache size
   sizes = sorted(runs)
   given = {int(k): float(v) for k, v in (h.split("=") for h in a.hit)}
   def hit_rate(s):
       rows = runs[s]
       if all(r["cached"] is not None for r in rows):
           return sum(r["cached"] for r in rows) / sum(r["evaluated"] for r in rows)
       return given.get(s)
   R = a.rate
   if not R:   # fit ttft = t0 + new_tokens / R over every request that reports cached tokens
       ok = [r for s in sizes for r in runs[s] if r["cached"] is not None]
       if not ok: raise SystemExit("no tokens_cached in these files: pass --rate with your measured R_prefill")
       xs = [r["evaluated"] - r["cached"] for r in ok]; ys = [r["ttft"] for r in ok]
       mx, my = st.mean(xs), st.mean(ys)
       slope = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
       R = 1 / slope
       print(f"fit: ttft = {(my - slope * mx) * 1000:.1f} ms + new_tokens / {R:.0f} tokens/s")
       pt = [r for r in ok if r.get("prompt_ms")]
       if pt:   # cross-check with the server's own prefill timing
           print(f"server-reported prefill rate: {sum(r['prompt_n'] for r in pt) / sum(r['prompt_ms'] for r in pt) * 1000:.0f} tokens/s")
   base = sizes[0]; mean_prompt = st.mean(r["evaluated"] for r in runs[base])
   print("size        token_hit  mean_ttft_s  measured_saving_s  predicted_saving_s")
   for s in sizes:
       h, h0 = hit_rate(s), hit_rate(base)
       meas = st.mean(r["ttft"] for r in runs[base]) - st.mean(r["ttft"] for r in runs[s])
       pred = (h - h0) * mean_prompt / R if h is not None and h0 is not None else float("nan")
       hs = f"{h:.3f}" if h is not None else "n/a"
       print(f"{s:<11} {hs:>9} {st.mean(r['ttft'] for r in runs[s]):12.3f} {meas:18.3f} {pred:19.3f}")
   fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10, 4))
   known = [s for s in sizes if hit_rate(s) is not None]
   ax1.plot([str(s) for s in known], [hit_rate(s) for s in known], "-o")
   ax1.set_xlabel("cache size setting"); ax1.set_ylabel("token hit rate"); ax1.set_ylim(0, 1); ax1.grid(alpha=0.3)
   for s in sizes:
       turns = sorted({r["turn"] for r in runs[s]})
       ax2.plot(turns, [st.median(r["ttft"] for r in runs[s] if r["turn"] == t) for t in turns], "-o", label=str(s))
   ax2.set_xlabel("turn"); ax2.set_ylabel("median TTFT (s)"); ax2.set_ylim(0, None); ax2.grid(alpha=0.3)
   ax2.legend(title="cache size"); fig.tight_layout(); fig.savefig(a.out + ".png", dpi=150); print("wrote", a.out + ".png")
   ```
   <div class="expect">The file saves without output.</div>
2. Run it on the llama-server sweep and keep the text output.
   ```bash
   python3 analysis/replay_report.py "results/w20/llama_ram*.jsonl" | tee results/w20/replay_report.txt
   ```
   <div class="expect">A fit line with a small t0 (tens of milliseconds) and a prefill rate; a server-reported rate within about 20 percent of the fitted one; then four rows (0, 256, 1024, 4096) whose token_hit rises and mean_ttft falls; and "wrote results/w20/replay.png".</div>
3. Optional, GPU: compute vLLM's hit rates from the metric snapshots, then run the report with those rates and your GPU's prefill rate for this model (from your [Week 19](../../w19/) calibration, or measured as prompt tokens divided by TTFT on a cold run). With `--args`, `vllm_hits.py` prints the hit rates in the form the report expects.
   ```python
   # analysis/vllm_hits.py: token prefix hit rate from two /metrics snapshots (before and after a replay)
   import re, sys
   def read(path):
       v = {"hits": 0.0, "queries": 0.0}
       for line in open(path):
           if line.startswith("#") or not line.strip(): continue
           name, value = line.split()[0], float(line.split()[-1])
           if "prefix_cache_hits" in name: v["hits"] += value        # counters are in tokens
           elif "prefix_cache_queries" in name: v["queries"] += value
       return v
   args = [x for x in sys.argv[1:] if x != "--args"]
   for stem in args:                          # e.g. results/w20/vllm_kv134217728
       b, a = read(stem + ".before"), read(stem + ".after")
       q, h = a["queries"] - b["queries"], a["hits"] - b["hits"]
       rate = h / q if q else float("nan")
       if "--args" in sys.argv:               # print --hit SIZE=RATE for replay_report.py
           print(f"--hit {re.findall(r'(\d+)', stem)[-1]}={rate:.4f}", end=" ")
       else:
           print(f"{stem}: queried {q:.0f} tokens, hit {h:.0f}, hit rate {rate:.3f}")
   ```
   ```bash
   STEMS="results/w20/vllm_kv134217728 results/w20/vllm_kv268435456 results/w20/vllm_kv536870912 results/w20/vllm_kv1073741824"
   python3 analysis/vllm_hits.py $STEMS
   R_GPU=20000   # replace with your GPU's measured prefill rate for this model, in tokens/s
   python3 analysis/replay_report.py "results/w20/vllm_kv*.jsonl" --rate $R_GPU \
     $(python3 analysis/vllm_hits.py --args $STEMS) --out results/w20/replay_vllm | tee results/w20/replay_report_vllm.txt
   ```
   <div class="expect">vllm_hits.py prints one hit rate per KV size, rising from the 128 MiB run to the 512 MiB run and then level; the report prints the same table as for llama-server and writes results/w20/replay_vllm.png.</div>
   <div class="pitfall">The metric names differ between vLLM versions. If vllm_hits.py reports 0 queries, open a .after file, find the two prefix-cache counters (queries and hits), and adjust the two substrings in the script. Set R_GPU from your own measurement; the value in the command is only a placeholder.</div>
4. Open `results/w20/replay.png` next to `results/w20/mooncake_curve.png`. Check the three plots against the expectations derived in Lab 4: hit rate rising from about 0.58 toward 0.85, and TTFT by turn rising with the turn at the smallest cache but staying low and flat at the largest.
   ```bash
   ls -l results/w20/*.png
   ```
   <div class="expect">Three figures: mooncake_curve.png (plot a) and replay.png with plots (b) and (c) side by side, plus replay_vllm.png if you ran the GPU path.</div>
5. Complete `notes/w20.md` with deliverables (3) and (4), and copy the final versions of all plots' inputs (the jsonl files and environment records) into the commit.

## Check your result

- The fitted t0 must be positive and small (HTTP, tokenisation, one decode step). A negative t0 or an R far from the server-reported rate means a few outliers (a slow first request, background load) dominate; rerun or drop the first request.
- The row for the smallest cache must show a measured and predicted saving of exactly 0, because it is the baseline.
- Measured savings must rise with the hit rate. If a larger cache has a higher hit rate but a smaller saving, look for noise: repeat that run.
- Your prefill rate should match the order of magnitude from [Week 3](../../w03/)'s roofline for your model and tier: hundreds of tokens per second on a CPU for a 1.5B model, thousands on a GPU.
- Within about 30 percent between measured and predicted savings is the target; a larger gap must be explained with one of the causes below.

## Worked solution

The finished code and commands are in Steps 1 to 3. We tested the scripts on a stand-in server that only imitates llama-server's response fields, which proves that they run but says nothing about real performance, so no measurement is shown here. What follows is how to read your output and the reasoning for each answer.

**Reading the report, row by row.**

1. **The fit.** The intercept t0 is the per-request cost that caching cannot remove: the HTTP round trip, tokenisation and one decode step. The slope is 1 / R_prefill. The server-reported rate (prompt tokens processed divided by `prompt_ms`) is an independent estimate of R; if both agree within about 20 percent, the linear model of [Lesson 20.4](../l04-prefix-caching-basics/) describes your server well.
2. **The prediction.** For cache size s, predicted saving = (hit(s) − hit(0)) × mean prompt tokens / R. With Lab 4's workload, the gap between the slot-only and the perfect-cache hit rates is 0.848 − 0.580 = 0.268 of a mean 1,117-token prompt, about 299 tokens per request (derived by counting words, so treat it as approximate).
3. **What that means in seconds (illustration).** At an assumed 200 tokens per second, a plausible CPU rate for a 1.5B model, 299 tokens are about 1.5 s saved per request; at 1,400 tokens per second (the entry GPU's 8B rate) about 0.21 s. Your R replaces these assumptions.
4. **Plot (c).** At the smallest cache the median TTFT should rise roughly linearly with the turn, because each turn re-evaluates 182 more words of history; at the largest cache it should be nearly flat, because each turn evaluates only about 184 new tokens. That contrast is the cleanest visual evidence that the cache works.

**Explaining a gap larger than 30 percent.** Four causes account for most gaps; name the one your data supports.

1. **Tokenisation.** If the boundary between the previous prompt's final " A:" and the next turn's text tokenises differently, the match stops a token or two early. Harmless for hit rate, but check that `tokens_cached` equals the previous prompt's token count on one session.
2. **Slot selection and state restore.** Restoring a prompt state from the host cache copies its KV into the slot; this costs time that the model above does not include. It makes measured savings smaller than predicted, more so for an 8B model (about 200 MiB per state) than a 1.5B model.
3. **KV reads during prefill.** New tokens still attend to every cached token. A 184-token suffix after 1,400 cached tokens costs more per token than a 184-token prompt from scratch, so R fitted on mixed requests overstates the speed of long-context suffixes slightly.
4. **Noise and warm-up.** The first request of each run pays for warm-up (allocation, kernel selection on GPUs). With 72 requests per run, one slow outlier moves the mean visibly; compare medians or repeat runs.

**Model answers for `notes/w20.md`** (fill in your numbers):

- (3) "Token hit rate rose from [0.58] with no host cache to [0.84] at 4,096 MiB. The fitted prefill rate is [R] tokens/s with t0 = [t0] ms. Measured mean TTFT fell by [x] s against a predicted [y] s ([z] percent difference), [within 30 percent / explained by state-restore time, visible as ...]."
- (4) "Because every token after the first difference is recomputed, Project B's `app/` should put the system prompt and fixed tool definitions first, keep retrieved documents in a fixed order (by document ID), append conversation history without front truncation, and put volatile values such as timestamps last."

Finally, connect the two halves of the week in one sentence of your notes: the Mooncake simulation (Labs 2 and 3) says how much cache real traffic needs, and this replay says how much each cached token is worth on your hardware; multiplied together they give the prefill time a cache of a given size saves.

## Common mistakes

- **Using the mean of all requests as the baseline for each size.** The measured saving must compare each cache size with the smallest one over the same workload; comparing different workloads or different request counts mixes two variables.
- **Fitting R from TTFT against total prompt tokens.** The fit must use newly computed tokens (evaluated − cached); fitting on total tokens attributes cached tokens to the prefill rate and makes R look much higher than it is.
- **Leaving the placeholder prefill rate.** `R_GPU=20000` in Step 3 is a placeholder; a report run with it predicts savings for a GPU you may not have.
- **Comparing means when outliers dominate.** If one or two requests take many times longer than the rest, report medians alongside means and say which you used.
- **Writing conclusions without units or sources.** Every number in `notes/w20.md` should name the file it came from and its unit (tokens, seconds, MiB), so that a later reader can check it against the environment record.
