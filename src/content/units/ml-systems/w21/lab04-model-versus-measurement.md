---
course: "ml-systems"
week: 21
kind: "lab"
order: 4
title: "Compare measured speedup with the analytical model"
minutes: 20
summary: "Turn the four sweeps into speedup ratios versus concurrency, overlay the analytical model with your measured α and c, find where each configuration stops helping, and explain the largest gap."
covers:
  - "Per-request and system speedup ratios versus concurrency"
  - "The analytical S(α, γ, c) with the step-time model, overlaid on the measurements"
  - "The concurrency at which each configuration stops helping"
  - "An optional Cloud-tier run with vLLM to see the knee move"
needs:
  - "Labs 1 to 3: c, load.jsonl with all four tags, and the acceptance slices"
  - "Any machine with Python 3.10+, pandas and matplotlib (CPU only)"
  - "Optional: a Cloud-tier GPU for one hour for the vLLM step"
  - "About 60 minutes (plus the optional step)"
chapters:
  - { t: "0:00", title: "The task: does the model predict what you measured?" }
  - { t: "1:30", title: "The analysis script: ratios, α and the model" }
  - { t: "6:00", title: "Reading the two plots" }
  - { t: "9:30", title: "Where each configuration stops helping" }
  - { t: "12:30", title: "Explaining the gap between model and measurement" }
  - { t: "16:00", title: "Optional: the knee on a Cloud-tier GPU with vLLM" }
  - { t: "18:30", title: "Common mistakes" }
---

## The problem

You have measured everything the model of [Lesson 4](../l04-the-speedup-model/) and [Lesson 9](../l09-speculation-under-batching/) needs: c (Lab 1), a baseline (Lab 2) and acceptance for three configurations (Lab 3). Now put model and measurement side by side. Where they agree, you understand your system. Where they disagree, the gap points to a cost the model leaves out.

The model combines the speedup formula with the step-time model of Lesson 9. For B concurrent requests, a target with weight bytes W and F<sub>tok</sub> = 2 × parameters FLOPs per token, on hardware with bandwidth BW and effective FLOP rate P:

<div class="formula">ratio(B) = [E(α, γ) / (t(B(γ+1)) + γ·c·t(1))] / [1 / t(B)], &nbsp; t(n) = max(W/BW, n·F<sub>tok</sub>/P)</div>

**Deliverable.**

- <code>analysis/specdec.py</code>, and from it <code>results/w21/ratio_req.png</code> (per-request tokens/s ratio versus concurrency) and <code>results/w21/ratio_sys.png</code> (system tokens/s ratio), each with the model as dashed lines.
- In <code>notes/w21.md</code>: the acceptance table (with α and the model's batch-1 S), the two plots, the concurrency at which each configuration stops helping, and one paragraph explaining the largest gap between model and measurement.

**Question to answer:** at what concurrency does each configuration stop helping on your machine, and what does the model miss?

## Before you start

```bash
cd mlsys-testbed
python3 -c "import pandas as pd; d=pd.read_json('results/w21/load.jsonl', lines=True); print(d.groupby('tag').size())"
ls results/w21/accept-*.log
```

You should see four tags (none, draft4, draft8, ngram) with 8 rows each (6 on the CPU path), and eight slices. Have Lab 1's numbers at hand: the target's file size in bytes and your measured c.

## Steps

1. Write <code>analysis/specdec.py</code>. It reuses Lab 3's acceptance functions, computes the ratios against the baseline at the same prompt set and concurrency, evaluates the model, and draws both plots.

   ```python
   """Week 21 analysis: acceptance, speedup ratios versus concurrency, and the analytical model.
   Usage: python3 analysis/specdec.py results/w21 --bw 272e9 --flops 45e12 --params 4.0e9 --wbytes 2.5e9 --c 0.26"""
   import argparse, glob, os, re
   import pandas as pd
   import matplotlib
   matplotlib.use("Agg")
   import matplotlib.pyplot as plt

   ap = argparse.ArgumentParser()
   ap.add_argument("res")
   ap.add_argument("--bw", type=float, required=True, help="memory bandwidth, bytes/s")
   ap.add_argument("--flops", type=float, required=True, help="effective FLOP/s")
   ap.add_argument("--params", type=float, required=True, help="target parameters")
   ap.add_argument("--wbytes", type=float, required=True, help="target weight bytes (GGUF file size)")
   ap.add_argument("--c", type=float, required=True, help="measured draft cost for the draft-model tags")
   a = ap.parse_args()

   # acceptance() and alpha_from() are the same as in Lab 3's analysis/acceptance.py, copied so this script stands alone.
   def acceptance(path):
       """Sum the per-request acceptance lines; take the draft length per round from the last statistics line."""
       text = open(path, errors="replace").read()
       acc = gen = 0
       for m in re.finditer(r"draft acceptance rate = [\d.]+ \(\s*(\d+) accepted /\s*(\d+) generated\)", text):
           acc += int(m.group(1)); gen += int(m.group(2))
       stats = re.findall(r"statistics \w+:.*?#gen drafts = (\d+).*?#gen tokens = (\d+)", text, re.S)
       gamma_eff = int(stats[-1][1]) / int(stats[-1][0]) if stats and int(stats[-1][0]) else None
       return acc, gen, gamma_eff

   def alpha_from(rho, gamma):
       """Per-position alpha such that the mean accepted draft tokens per round, sum_{k=1..g} a^k, equals rho*g."""
       g = max(1, round(gamma)); target = rho * g
       lo, hi = 0.0, 0.9999
       for _ in range(60):
           mid = (lo + hi) / 2
           if sum(mid ** k for k in range(1, g + 1)) < target: lo = mid
           else: hi = mid
       return lo

   T = a.wbytes / a.bw                     # memory-bound step time, s
   Ftok = 2 * a.params                     # FLOP per token
   step = lambda n: max(T, n * Ftok / a.flops)
   def model_ratio(B, alpha, gamma, c):
       E = (1 - alpha ** (gamma + 1)) / (1 - alpha)
       return (E / (step(B * (gamma + 1)) + gamma * c * T)) / (1 / step(B))

   rows = []
   for p in sorted(glob.glob(os.path.join(a.res, "accept-*-*.log"))):
       tag, fset = os.path.basename(p)[len("accept-"):-4].rsplit("-", 1)
       if tag == "none": continue
       acc, gen, g_eff = acceptance(p)
       if gen == 0: continue
       rho = acc / gen
       gamma = g_eff or float(re.sub(r"\D", "", tag) or 4)
       alpha = alpha_from(rho, gamma)
       c = 0.0 if tag.startswith("ngram") else a.c
       rows.append(dict(tag=tag, file=fset, accepted=acc, generated=gen, rho=round(rho, 3),
                        gamma=round(gamma, 2), alpha=round(alpha, 3), c=c,
                        S_model=round(model_ratio(1, alpha, max(1, round(gamma)), c), 2)))
   acc_df = pd.DataFrame(rows)
   print("Acceptance by configuration and prompt set\n", acc_df.to_string(index=False))

   load = pd.read_json(os.path.join(a.res, "load.jsonl"), lines=True)
   load["file"] = load["file"].map(lambda f: os.path.basename(f).replace(".txt", ""))
   load = load.groupby(["tag", "file", "conc"], as_index=False)[["sys_tok_s", "req_tok_s_p50"]].mean()
   base = load[load.tag == "none"].set_index(["file", "conc"])
   spec = load[load.tag != "none"].copy()
   for col in ("sys_tok_s", "req_tok_s_p50"):
       spec[col + "_ratio"] = [getattr(r, col) / base.loc[(r.file, r.conc), col] for r in spec.itertuples()]
   print("\nRatios versus no speculation\n",
         spec[["tag", "file", "conc", "req_tok_s_p50_ratio", "sys_tok_s_ratio"]].round(2).to_string(index=False))

   summary = []
   for metric, fname, label in (("req_tok_s_p50_ratio", "ratio_req.png", "per-request tokens/s ratio (p50)"),
                                ("sys_tok_s_ratio", "ratio_sys.png", "system tokens/s ratio")):
       fig, ax = plt.subplots(figsize=(7, 4.5))
       for (tag, fset), g in spec.groupby(["tag", "file"]):
           line, = ax.plot(g.conc, g[metric], "o-", label=f"{tag} / {fset} measured")
           r = acc_df[(acc_df.tag == tag) & (acc_df.file == fset)]
           if len(r):
               r = r.iloc[0]; Bs = range(1, int(g.conc.max()) + 1)
               ax.plot(Bs, [model_ratio(B, r.alpha, max(1, round(r.gamma)), r.c) for B in Bs], "--",
                       color=line.get_color(), alpha=0.6)
           below = g[g[metric] < 1].conc
           summary.append(dict(metric=metric, tag=tag, file=fset,
                               first_conc_below_1=int(below.min()) if len(below) else None))
       ax.axhline(1, color="gray", lw=1)
       ticks = sorted(spec.conc.unique())
       ax.set_xscale("log", base=2); ax.set_xticks(ticks); ax.set_xticklabels([str(t) for t in ticks])
       ax.set_xlabel("concurrency"); ax.set_ylabel(label)
       ax.set_title("Speculation versus no speculation (dashed: analytical model)")
       ax.legend(fontsize=7); fig.tight_layout(); fig.savefig(os.path.join(a.res, fname), dpi=120)
   sm = pd.DataFrame(summary); sm["first_conc_below_1"] = sm["first_conc_below_1"].astype("Int64")
   print("\nWhere each ratio first drops below 1 (<NA>: never in the measured range)\n", sm.to_string(index=False))
   acc_df.to_csv(os.path.join(a.res, "acceptance.csv"), index=False)
   spec.to_csv(os.path.join(a.res, "ratios.csv"), index=False)
   ```

   <div class="expect">python3 -m py_compile analysis/specdec.py prints nothing.</div>

2. Run it with your tier's numbers. For the Entry tier and the 4B target, use 272 GB/s, 45 TFLOPS (both estimates from the Hardware tab), 4.0 × 10<sup>9</sup> parameters, the target's file size and your c.

   ```bash
   python3 analysis/specdec.py results/w21 --bw 272e9 --flops 45e12 --params 4.0e9 \
       --wbytes $(stat -c %s models/Qwen3-4B-Q4_K_M.gguf) --c 0.35      # use your c from Lab 1
   # Apple Silicon (macOS stat): --wbytes $(stat -f %z models/Qwen3-4B-Q4_K_M.gguf) --bw 273e9 and your FLOP estimate
   # CPU-only path: --bw 90e9 --flops <your Week 4 measurement> --params 1.7e9 --wbytes <1.7B file size>
   ```

   <div class="expect">Three printed tables (acceptance with alpha and S_model, ratios versus no speculation, and where each ratio first drops below 1) and two PNG files in results/w21/.</div>

3. Open both plots. Solid lines with dots are your measurements; dashed lines of the same colour are the model. A horizontal grey line marks 1 (no gain). For each configuration and prompt set, note the concurrency where the measured ratio crosses 1, and whether the model predicted it.

   <div class="expect">Grounded prompts above free prompts for every configuration; draft8 below draft4 on free prompts; ratios that fall with concurrency, faster in the measurement than in the model.</div>

4. Write the results and the gap paragraph into <code>notes/w21.md</code> (see the worked solution for how to reason about the gap).

5. Optional, Cloud tier: repeat one configuration at much higher concurrency with vLLM to see the knee move (a Project B preview; skip it without losing anything needed later). Start vLLM with the n-gram configuration below (syntax from the vLLM speculative decoding docs), then run the load generator against port 8000 at concurrency 1 to 64, once with and once without the speculative config.

   ```bash
   vllm serve Qwen/Qwen3-8B --port 8000 \
     --speculative-config '{"method": "ngram", "num_speculative_tokens": 4, "prompt_lookup_min": 2, "prompt_lookup_max": 5}'
   # in a second shell:
   for c in 1 2 4 8 16 32 64; do
     URL=http://127.0.0.1:8000/v1/chat/completions MODEL=Qwen/Qwen3-8B \
       python3 bench/specdec/load.py $c bench/specdec/grounded.txt vllm-ngram >> results/w21/load-vllm.jsonl
   done
   ```

   <div class="expect">One JSON line per concurrency. Repeat without --speculative-config using the tag vllm-none, and compare the two at each concurrency. Note the vLLM version you used.</div>

## Check your result

- The model's batch-1 S (column S_model) should be the right order of magnitude for the measured ratio at concurrency 1. A measured ratio well below the model at concurrency 1 means real per-round overheads (Lesson 8), not a bad α.
- For every configuration, the ratio should not rise with concurrency. If it does, the baseline was measured under different conditions; re-run it.
- The n-gram configuration on grounded prompts should have the highest ratio at concurrency 1, because its c is near 0 and its α on copy-heavy text is high.
- On the CPU path, the draft-model ratios should be near or below 1 even at concurrency 1, as Lab 1's c around 0.6 predicted. If they are clearly above 1, recheck c.
- In the optional vLLM run on the Cloud tier, an 8B BF16 model with γ = 4 verifies 5 tokens per request, so the model puts the knee near 295 / 5 ≈ 59 requests. The measured ratio should hold up much longer than on the Entry tier and fall somewhere below that point (attention and overheads move it earlier).

## Worked solution

**How the script works.**

1. <code>acceptance()</code> and <code>alpha_from()</code> are Lab 3's functions: they give the log's rate, the draft tokens per round γ and the per-position α for each slice.
2. <code>model_ratio(B, α, γ, c)</code> implements the formula above. It uses the memory-bound step t(1) = W/BW for the draft cost, so c is relative to a batch-1 target step, exactly how Lab 1 measured it.
3. The ratio table divides each configuration's tokens/s by the baseline's at the same prompt set and concurrency. Duplicate rows (re-runs) are averaged.
4. For each metric it plots measured ratios and, dashed, the model at every concurrency from 1 to the largest you measured, then reports the first measured concurrency with a ratio below 1.

**Output on synthetic data (not a measurement).** To test the script end to end without a GPU, we generated a synthetic <code>results/w21/</code>: log slices simulated with known per-position acceptance (as in Lab 3's worked solution), and load rows computed from the model for the Entry tier with a 4B target (2.45 GB, c = 0.26) plus a made-up overhead that grows with concurrency. We ran the command of step 2 with <code>--wbytes 2.45e9 --c 0.26</code>. The acceptance table it printed:

```
Acceptance by configuration and prompt set
    tag     file  accepted  generated   rho  gamma  alpha    c  S_model
draft4     free      8094      29332 0.276    4.0  0.548 0.26     1.03
draft4 grounded     10868      18388 0.591    4.0  0.800 0.26     1.65
draft8     free      8359      56504 0.148    8.0  0.544 0.26     0.71
draft8 grounded     11949      28440 0.420    8.0  0.802 0.26     1.42
 ngram     free      3028     197568 0.015   16.0  0.197 0.00     1.25
 ngram grounded     10746      75264 0.143   16.0  0.696 0.00     3.28
```

and the crossing points (per-request metric):

```
 ngram grounded     8                 0.79             0.79

Where each ratio first drops below 1 (<NA>: never in the measured range)
              metric    tag     file  first_conc_below_1
req_tok_s_p50_ratio draft4     free                   1
req_tok_s_p50_ratio draft4 grounded                   4
req_tok_s_p50_ratio draft8     free                   1
req_tok_s_p50_ratio draft8 grounded                   4
```

The falling ratios in the synthetic data come from the overhead we put in, so do not read them as a finding. What the output does show is how to read your own:

- **α and S_model.** On the synthetic grounded set the model predicts 1.65x for draft4 and 1.42x for draft8 at batch 1: with c = 0.26, eight draft tokens cost more than they earn even at α = 0.8. On the free set draft4 barely breaks even (1.03) and draft8 loses (0.71). These are Lesson 4's tables applied to your α and c.
- **The model's knee.** With a 4B target at about 4.9 bits per weight on the Entry tier, the knee is near 50 verify tokens per step. Draft4 verifies 5 tokens per request, so the model stays flat up to about 10 requests, which covers the whole measured range: the dashed lines for draft4 and draft8 are almost horizontal. The n-gram drafter with up to 16 tokens verifies up to 17 per request, so its dashed line bends down from about 3 requests.

**What to expect on your machine, and how to explain the gap (derived, not measured).** The model says draft-model speculation should keep its batch-1 ratio across concurrency 1 to 8 on a GPU. In practice the measured ratio usually falls with concurrency. Candidate explanations, in the order to check them:

1. *Per-round overheads.* The draft runs extra kernel launches and the rejection sampler every round, for every slot. These do not shrink with batching, so their share grows as the baseline gets more efficient (Lesson 8).
2. *Draft cost under batching.* The model charges γ·c·t(1) per round at every concurrency. If the engine drafts slot by slot, or the draft is partly on the CPU, the draft's time grows with concurrency.
3. *Attention and dequantisation.* Both add compute per verify token and move the real knee earlier than the weight-only estimate (Lesson 1).
4. *Correlated acceptance.* The model's α assumes independence; on grounded prompts long accepted runs can make the measured gain larger than the model's at batch 1 (Lesson 8).

Your gap paragraph should name the largest gap (usually the slope of the draft-model ratios with concurrency, or the size of the n-gram gain on grounded prompts), the candidate explanation it fits, and one experiment that would confirm it, for example timing the draft alone at concurrency 8.

**Answering the question.** For each configuration, report the first concurrency at which the per-request ratio falls below 1, from the third table, next to the model's prediction. A typical pattern on an Entry-tier GPU: draft8 on free prompts loses already at concurrency 1; draft4 on free prompts helps little or not at all; the draft model on grounded prompts helps at low concurrency; n-gram lookup on grounded prompts helps the most and for the longest. On the CPU path, only n-gram lookup on grounded prompts is likely to help at all, because the CPU has little idle compute and the draft is relatively expensive.

## Common mistakes

- **Using the log's rate as α in the model.** It understates α and makes the model too pessimistic, more so for longer drafts. Fix: use the α column.
- **Wrong units in the arguments.** <code>--bw</code> is in bytes per second (272e9, not 272) and <code>--wbytes</code> in bytes. Fix: check that the model's batch-1 S is between about 0.5 and 7; anything outside means a unit error.
- **Comparing across prompt sets.** A ratio must divide speculation by the baseline on the same prompt set and concurrency; the script does this, hand calculations often do not.
- **Over-reading one noisy point.** With 4 requests per worker, a single slow request moves the median. Fix: look at the trend over concurrency, and re-run a configuration if one point is out of line with its neighbours.
- **Forgetting to record the vLLM version and GPU in the optional step.** Fix: run <code>bash env/capture.sh results/w21/env-cloud.txt</code> on the cloud machine before the run.
