---
course: "ml-systems"
week: 19
kind: "lab"
order: 1
title: "Get a trace and calibrate the cost model"
minutes: 15
summary: "Prepare everything the scheduler simulator needs (a request trace and your own hardware numbers) and use them to predict N*, a token budget and the server's ceilings on paper."
covers:
  - "Downloading the Azure conversation trace, or generating a synthetic one"
  - "Summarising a trace: rates, burstiness and length distributions"
  - "Turning llama-bench numbers into simulator parameters"
  - "Predicting N*, a TPOT-safe budget and the compute and KV ceilings"
needs:
  - "Any machine with Python 3.10+, pandas and matplotlib (CPU only is fine)"
  - "Project A from earlier weeks: env/capture.sh and the llama.cpp build pinned in Week 2"
  - "Your Week 3 llama-bench results for Llama-3.1-8B Q4_K_M, or about 10 minutes to rerun them"
  - "About 45 minutes"
chapters:
  - { t: "0:00", title: "The task and what a good answer looks like" }
  - { t: "1:30", title: "Folders, environment record and the trace" }
  - { t: "4:00", title: "Reading the trace: rate, bursts, lengths" }
  - { t: "7:00", title: "From llama-bench numbers to simulator inputs" }
  - { t: "10:30", title: "Predictions on paper and how to read them" }
  - { t: "13:30", title: "Common mistakes" }
---

## The problem

The rest of this week's lab compares scheduling policies, first in a simulator and then in vLLM. A simulator is only as good as its inputs, so this first problem gathers them: a **trace** (a list of requests with arrival times, prompt lengths and output lengths) and the **cost-model numbers** of your own hardware that the step-time model of [Lesson 19.3](../l03-chunked-prefill/) needs.

Then you use them before any simulation, the way [Lesson 19.9](../l09-three-ceilings/) did, to predict three things: the free-token crossover N&#42;, the largest token budget that meets a TPOT target, and the compute and KV ceilings in requests per second.

**Deliverables.**

- `results/w19/env.txt` (environment record), the trace in `traces/`, `results/w19/calibration.json`.
- `analysis/trace_stats.py` and `analysis/calibrate.py`.
- In `notes/w19.md`, a section "Predictions" with your N&#42;, budget and ceilings, and one sentence on which ceiling binds first and why.

**Question to answer.** For your hardware and this trace, which resource limits the server first, and at roughly what request rate?

## Before you start

You need Project A (`mlsys-testbed/`) with `env/capture.sh` from [Week 0](../../w00/), the llama.cpp build pinned in [Week 2](../../w02/), and a Python virtual environment with pandas and matplotlib.

```bash
cd mlsys-testbed
. .venv/bin/activate
python -c "import pandas, matplotlib; print(pandas.__version__, matplotlib.__version__)"
```

This lab calibrates for **Llama-3.1-8B-Instruct at Q4_K_M** (about 4.9 GB, 4.9 bits per weight), the model of [Week 3](../../w03/). If your accelerator has less than 8 GB free, use the 1 to 2B model from Week 2 and change the KV numbers in Step 5 accordingly. CPU-only and Apple Silicon learners calibrate with their CPU or Metal numbers: the simulator then models a slower server, which is fine.

## Steps

1. Create the folders for this week and record the environment. Every number this week gets an environment record, so do this first.

   ```bash
   mkdir -p results/w19 traces bench analysis notes
   bash env/capture.sh results/w19/env.txt
   ```

   <div class="expect">results/w19/env.txt exists and names your machine tier, driver, llama.cpp commit and Python version.</div>

2. Download the Azure LLM inference trace (2023, conversation part). It has three columns: `TIMESTAMP`, `ContextTokens` (prompt length) and `GeneratedTokens` (output length).

   ```bash
   curl -L -o traces/azure_conv_2023.csv \
     https://github.com/Azure/AzurePublicDataset/raw/master/data/AzureLLMInferenceTrace_conv.csv
   head -3 traces/azure_conv_2023.csv
   ```

   <div class="expect">A header line TIMESTAMP,ContextTokens,GeneratedTokens followed by rows such as a timestamp with fractional seconds and two integers. If the file instead contains an HTML or JSON error message, the download failed: use Step 3.</div>

3. Write a synthetic trace generator. Use it if you cannot download the Azure trace, and keep it anyway: it lets you control burstiness and lengths one at a time later. Arrivals have gamma-distributed gaps (shape 1 is Poisson; below 1 is burstier) and lengths are lognormal.

   ```python
   # bench/make_trace.py : write a synthetic trace with the Azure trace's three columns
   import argparse, math, random
   import pandas as pd

   p = argparse.ArgumentParser()
   p.add_argument("out")
   p.add_argument("--n", type=int, default=2000)
   p.add_argument("--rate", type=float, default=1.0)       # mean requests per second (sched_sim rescales anyway)
   p.add_argument("--burst", type=float, default=0.5)      # gamma shape of gaps: 1 = Poisson, below 1 = burstier
   p.add_argument("--prompt-median", type=float, default=1000)
   p.add_argument("--output-median", type=float, default=150)
   p.add_argument("--sigma", type=float, default=0.8)      # lognormal spread of both lengths
   p.add_argument("--seed", type=int, default=1)
   a = p.parse_args()
   rng = random.Random(a.seed)
   t, rows = 0.0, []
   start = pd.Timestamp("2023-11-16 18:00:00")
   for _ in range(a.n):
       t += rng.gammavariate(a.burst, 1.0 / (a.burst * a.rate))   # mean gap = 1 / rate
       rows.append(dict(TIMESTAMP=(start + pd.Timedelta(seconds=t)).strftime("%Y-%m-%d %H:%M:%S.%f"),
                        ContextTokens=max(1, round(rng.lognormvariate(math.log(a.prompt_median), a.sigma))),
                        GeneratedTokens=max(1, round(rng.lognormvariate(math.log(a.output_median), a.sigma)))))
   pd.DataFrame(rows).to_csv(a.out, index=False)
   print(f"wrote {a.n} requests to {a.out}")
   ```

   ```bash
   python bench/make_trace.py traces/synth.csv
   ```

   <div class="expect">wrote 2000 requests to traces/synth.csv, and the file starts with the same header as the Azure trace.</div>

4. Summarise the trace. The simulator uses the first 800 rows and clips prompts at 4,000 and outputs at 500 tokens, so report the statistics it will actually see. The inter-arrival **coefficient of variation** (CV, standard deviation over mean of the gaps) measures burstiness: 1.0 is Poisson, above 1 is burstier.

   ```python
   # analysis/trace_stats.py : summarise a trace with TIMESTAMP, ContextTokens, GeneratedTokens columns
   import sys
   import pandas as pd

   path = sys.argv[1]
   n = int(sys.argv[2]) if len(sys.argv) > 2 else 800            # the simulator uses the first 800 rows
   df = pd.read_csv(path).head(n)
   t = pd.to_datetime(df.TIMESTAMP)
   gaps = t.diff().dt.total_seconds().dropna()
   dur = (t.iloc[-1] - t.iloc[0]).total_seconds()
   print(f"rows {len(df)}, span {dur:.0f} s, mean rate {len(df) / dur:.2f} req/s, "
         f"inter-arrival CV {gaps.std() / gaps.mean():.2f} (1.0 = Poisson)")
   for col in ["ContextTokens", "GeneratedTokens"]:
       x = df[col]
       print(f"{col:16s} mean {x.mean():7.0f}  median {x.median():6.0f}  p90 {x.quantile(.9):6.0f}  "
             f"p99 {x.quantile(.99):6.0f}  max {x.max():6.0f}  CV {x.std() / x.mean():.2f}")
   print(f"prompts above 4000 tokens (clipped by the simulator): {(df.ContextTokens > 4000).mean():.1%}; "
         f"outputs above 500: {(df.GeneratedTokens > 500).mean():.1%}")
   print(f"means after clipping: prompt {df.ContextTokens.clip(1, 4000).mean():.0f}, "
         f"output {df.GeneratedTokens.clip(1, 500).mean():.0f}")
   ```

   ```bash
   python analysis/trace_stats.py traces/azure_conv_2023.csv | tee results/w19/trace_stats.txt
   ```

   <div class="expect">Five lines: the span and mean rate, one line each for prompt and output lengths, the clipped fractions, and the clipped means. Medians below means and CVs near or above 1 are normal: LLM lengths are skewed.</div>

5. Collect the cost-model numbers. You need five inputs, most of them from earlier weeks.

   | Input | Where it comes from | Entry-tier estimate |
   |---|---|---|
   | decode tokens/s at batch 1 (`--tg-tps`) | llama-bench `-n 128` at depth 0 | 50 |
   | prompt tokens/s (`--pp-tps`) | llama-bench `-p 1024` | 1,400 |
   | weight bytes (`--w-bytes`) | the GGUF file size | 4.9e9 |
   | KV bytes per token (`--kv-bytes`) | layers × KV heads × head dim × 2 × 2 bytes | 32 × 8 × 128 × 2 × 2 = 131,072 |
   | KV budget in tokens (`--kv-tokens`) | your Week 5 measurement, or free memory / KV bytes per token | 16,000 |

   If you do not have the first two from Week 3, rerun them now (drop `-ngl 99` on a CPU-only build):

   ```bash
   B=build/llama-cuda/bin; M=models/Meta-Llama-3.1-8B-Instruct-Q4_K_M.gguf   # your paths from Weeks 2 and 3
   $B/llama-bench -m $M -ngl 99 -p 1024 -n 0 -r 5 -o jsonl > results/w19/pp.jsonl
   $B/llama-bench -m $M -ngl 99 -p 0 -n 128 -r 5 -o jsonl > results/w19/tg.jsonl
   python -c "import json; [print(f, json.loads(l)['avg_ts']) for f in ['results/w19/pp.jsonl','results/w19/tg.jsonl'] for l in open(f)]"
   ```

   <div class="expect">Two numbers: prompt tokens per second (hundreds to a few thousand on a GPU, tens to low hundreds on a CPU) and decode tokens per second (tens on a GPU for an 8B model, single digits to low tens on a CPU).</div>

6. Turn the inputs into simulator flags and paper predictions. The script defines `tg_ms` as the weight-streaming part of a decode step (the measured step time minus the overhead c), computes N&#42; and a TPOT-safe budget as in [Lesson 19.3](../l03-chunked-prefill/), and the ceilings as in [Lesson 19.9](../l09-three-ceilings/).

   ```python
   # analysis/calibrate.py : turn your measurements into simulator flags and paper predictions
   import argparse, json

   p = argparse.ArgumentParser()
   p.add_argument("--tg-tps", type=float, required=True)    # decode tokens/s at batch 1 (llama-bench tg)
   p.add_argument("--pp-tps", type=float, required=True)    # prompt tokens/s (llama-bench pp1024)
   p.add_argument("--c-ms", type=float, default=2.0)        # fixed per-step overhead (your Week 2 fit, or 2 ms)
   p.add_argument("--w-bytes", type=float, required=True)   # weight bytes (the model file size)
   p.add_argument("--kv-bytes", type=float, required=True)  # KV bytes per token
   p.add_argument("--kv-tokens", type=int, required=True)   # KV budget in tokens
   p.add_argument("--prompt", type=float, required=True)    # mean prompt tokens (after clipping)
   p.add_argument("--output", type=float, required=True)    # mean output tokens (after clipping)
   p.add_argument("--tpot-slo", type=float, default=0.1)    # seconds
   p.add_argument("--out", default="results/w19/calibration.json")
   a = p.parse_args()

   tg_ms = 1000 / a.tg_tps - a.c_ms                         # weight-streaming part of a decode step
   n_star = a.pp_tps * tg_ms / 1000                          # tokens that ride free on a decode step
   budget = (a.tpot_slo - a.c_ms / 1000) * a.pp_tps          # largest budget whose step meets the TPOT SLO
   lam_prefill = a.pp_tps / a.prompt                         # prefill-only ceiling
   lam_compute = a.pp_tps / (a.prompt + a.output)            # every token costs 1/R in a busy server
   held = a.prompt + a.output / 2                            # KV tokens held by an average running request
   l_max = 0.95 * a.kv_tokens / held                         # the simulator admits up to 95% of the budget
   w_low = a.prompt / a.pp_tps + a.output * (tg_ms + a.c_ms) / 1000   # time in system at low load
   lam_kv = l_max / w_low
   r = dict(tg_ms=round(tg_ms, 2), n_star=round(n_star, 1), budget_from_tpot=int(budget),
            lam_prefill_only=round(lam_prefill, 3), lam_compute=round(lam_compute, 3),
            kv_tokens_per_request=round(held), l_max=round(l_max, 1), w_low_load_s=round(w_low, 2),
            lam_kv=round(lam_kv, 3), binding=("compute" if lam_compute < lam_kv else "KV memory"))
   print(json.dumps(r, indent=1))
   print("simulator flags:", f"--pp-tps {a.pp_tps} --tg-ms {tg_ms:.2f} --c-ms {a.c_ms} --w-bytes {a.w_bytes:.3g} "
         f"--kv-bytes {a.kv_bytes:.0f} --kv-tokens {a.kv_tokens}")
   json.dump(dict(inputs=vars(a), predictions=r), open(a.out, "w"), indent=1)
   ```

   ```bash
   # replace every number with yours; --prompt and --output are the clipped means from Step 4
   python analysis/calibrate.py --tg-tps 50 --pp-tps 1400 --c-ms 2 --w-bytes 4.9e9 \
     --kv-bytes 131072 --kv-tokens 16000 --prompt 1262 --output 190
   ```

   <div class="expect">A JSON block with n_star, budget_from_tpot, the three rates lam_prefill_only, lam_compute and lam_kv, and the binding resource, followed by a line of simulator flags. results/w19/calibration.json now exists.</div>

7. Write the "Predictions" section of `notes/w19.md`: N&#42;, the TPOT-safe budget, the compute and KV ceilings, which binds, and the simulator flags line. Lab 19.3 will compare these predictions with the simulator.

## Check your result

- `tg_ms` should be close to weight bytes divided by your memory bandwidth (4.9 GB / 272 GB/s ≈ 18 ms on the entry tier). If it is far larger, your decode measurement includes something else (a CPU fallback, a small `-ngl`).
- N&#42; should be tens of tokens on an entry-tier GPU and in the low hundreds on an H100 ([Lesson 19.3](../l03-chunked-prefill/)). On a CPU it can be below 10, because CPU prefill is slow relative to memory bandwidth.
- `budget_from_tpot` must be larger than N&#42;; if it is not, your TPOT target is tighter than one memory-bound decode step and no budget can meet it.
- `lam_compute` must be below `lam_prefill_only`, because output tokens also cost compute in a busy server.
- On the entry tier with conversation-like traffic, compute should bind before KV, as in Lesson 19.9.

## Worked solution

The complete code is the three scripts of Steps 3, 4 and 6. The full sequence on a machine where the Azure download is not available is:

```bash
cd mlsys-testbed && mkdir -p results/w19 traces bench analysis notes
bash env/capture.sh results/w19/env.txt
python bench/make_trace.py traces/synth.csv
python analysis/trace_stats.py traces/synth.csv | tee results/w19/trace_stats.txt
python analysis/calibrate.py --tg-tps 50 --pp-tps 1400 --c-ms 2 --w-bytes 4.9e9 \
  --kv-bytes 131072 --kv-tokens 16000 --prompt 1262 --output 190
```

**Actual output** (input: the synthetic trace generated by Step 3 with its default seed, and the entry-tier estimates from the table in Step 5 rather than a measurement; your numbers will differ):

```text
rows 800, span 874 s, mean rate 0.92 req/s, inter-arrival CV 1.41 (1.0 = Poisson)
ContextTokens    mean    1346  median    992  p90   2762  p99   5794  max  17906  CV 1.04
GeneratedTokens  mean     207  median    154  p90    423  p99    922  max   2808  CV 1.02
prompts above 4000 tokens (clipped by the simulator): 3.1%; outputs above 500: 5.6%
means after clipping: prompt 1262, output 190
{
 "tg_ms": 18.0,
 "n_star": 25.2,
 "budget_from_tpot": 137,
 "lam_prefill_only": 1.109,
 "lam_compute": 0.964,
 "kv_tokens_per_request": 1357,
 "l_max": 11.2,
 "w_low_load_s": 4.7,
 "lam_kv": 2.383,
 "binding": "compute"
}
simulator flags: --pp-tps 1400.0 --tg-ms 18.00 --c-ms 2.0 --w-bytes 4.9e+09 --kv-bytes 131072 --kv-tokens 16000
```

**How to read it, step by step.**

1. **The trace.** The synthetic trace is bursty (CV 1.41 versus 1.0 for Poisson) and its lengths are skewed (means above medians). Burstiness and skew both push the latency knee to lower load than the averages suggest ([Lesson 19.8](../l08-goodput-and-queueing/)).
2. **N* ≈ 25 tokens.** A decode step takes 18 ms of weight streaming; in that time the GPU could process 1,400 × 0.018 ≈ 25 prompt tokens for free.
3. **Budget ≈ 137 tokens.** A step of N tokens takes 2 ms + N/1,400 s once N is above N&#42;. Setting that equal to the 100 ms TPOT target gives N = 0.098 × 1,400 ≈ 137. We will use 128 as the simulator default.
4. **Compute ceiling ≈ 0.96 requests/s.** Each request brings 1,262 + 190 = 1,452 tokens, each costing 1/1,400 s in a busy server.
5. **KV ceiling ≈ 2.4 requests/s.** An average running request holds 1,262 + 95 = 1,357 tokens, so 0.95 × 16,000 / 1,357 ≈ 11.2 requests fit. At low load each stays about 4.7 s, so by Little's law the cache fills at about 11.2 / 4.7 ≈ 2.4 requests/s.

**Answer to the question.** On the entry tier with this trace, prefill compute binds first, at a hard limit of about 0.96 requests/s; KV memory would bind only at about 2.4 requests/s. Because the trace is bursty and its lengths skewed, expect goodput well below 0.96. Lesson 19.9's Poisson example landed at about half the ceiling, and a burstier trace should land lower still. Lab 19.3 tests that expectation.

## Common mistakes

- **Using the unclipped means.** The simulator clips prompts at 4,000 and outputs at 500 tokens. Predictions from unclipped means will not match its results. Use the "means after clipping" line.
- **Putting the whole decode step into `--tg-ms`.** The simulator adds the overhead c to every step itself. Pass the measured step time minus c, which is what `calibrate.py` computes for you.
- **Mixing models.** Prefill and decode numbers from one model, KV bytes from another. Check that all five inputs describe the same model file and precision.
- **A failed download that looks like a file.** `curl` saves an error page with exit status 0 when the server answers with an error. Always look at `head -3` before using a trace.
- **No environment record.** A calibration without `env.txt` cannot be compared with next week's numbers. Run `env/capture.sh` before measuring, not after.
