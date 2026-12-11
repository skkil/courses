---
course: "ml-systems"
week: 19
kind: "lab"
order: 3
title: "Compare policies and token budgets in simulation"
minutes: 22
summary: "Run the simulator across request rates for three policies and across token budgets, find each policy's goodput, and check the predictions you made on paper."
covers:
  - "Sweeping request rate and reading the latency knee"
  - "Goodput at 90 percent attainment for no chunking, chunking and priority"
  - "A token-budget sweep compared with N* and the TPOT-safe budget"
  - "Checking the paper ceilings against simulated attainment"
needs:
  - "Any machine with Python 3.10+, pandas and matplotlib (CPU only)"
  - "Lab 19.1's trace and calibration.json, Lab 19.2's simulator"
  - "About 60 minutes"
chapters:
  - { t: "0:00", title: "The task and the four questions" }
  - { t: "1:40", title: "Rate sweeps for three policies" }
  - { t: "5:30", title: "Plotting attainment, TTFT and gaps" }
  - { t: "9:00", title: "Goodput and the stalls of no chunking" }
  - { t: "12:30", title: "The token-budget sweep against N*" }
  - { t: "16:00", title: "Who pays for priority, and the ceilings check" }
  - { t: "19:30", title: "Common mistakes" }
---

## The problem

You have a simulator ([Lab 19.2](../lab02-build-scheduler-simulator/)) and paper predictions ([Lab 19.1](../lab01-calibrate-and-trace/)). Now use them. Run each policy over a range of request rates, plot what happens as load grows, and report **goodput**: the highest rate at which at least 90 percent of requests meet their SLO ([Lesson 19.8](../l08-goodput-and-queueing/)). Then sweep the token budget at one rate and see where the best budget falls relative to N&#42; ([Lesson 19.3](../l03-chunked-prefill/)).

**Deliverables.**

- `results/w19/sim_nochunk.jsonl`, `sim_chunked.jsonl`, `sim_priority.jsonl`, `sim_budget.jsonl`.
- `analysis/plot_sched.py`, `analysis/plot_budget.py`, `results/w19/policies.png` and `results/w19/budget.png`.
- In `notes/w19.md`, answers to the four questions below.

**Questions to answer.**

- (a) What is the goodput of each policy at 90 percent attainment?
- (b) Where does the no-chunking policy's p99 maximum inter-token gap settle, and why there?
- (c) Is the best token budget near the N&#42; from your calibration?
- (d) How do the compute and KV ceilings you predicted compare with the rate at which attainment falls?

## Before you start

You need `bench/sched_sim.py` (Lab 19.2), a trace and `results/w19/calibration.json` (Lab 19.1). Put your simulator flags (the last line printed by `calibrate.py`) and your trace in shell variables. With the entry-tier estimates, the flags equal the simulator's defaults and `FLAGS` can stay empty.

```bash
cd mlsys-testbed && . .venv/bin/activate
T=traces/azure_conv_2023.csv          # or traces/synth.csv
FLAGS=""                              # e.g. "--pp-tps 1400 --tg-ms 18 --c-ms 2 --w-bytes 4.9e9 --kv-bytes 131072 --kv-tokens 16000"
```

The default rates (0.1 to 1.0 requests/s) suit a server whose compute ceiling is about 1 request/s, the entry-tier case. With the defaults, skip the next command. On other hardware, use the same fractions of your own ceiling:

```bash
RATES=$(python -c "import json; l=json.load(open('results/w19/calibration.json'))['predictions']['lam_compute']; print(','.join(f'{f*l:.3g}' for f in [0.1,0.2,0.3,0.4,0.5,0.6,0.8,1.0]))")
echo $RATES
```

## Steps

1. Run the rate sweep for the three policies. Each line of output is one rate. Only the policy changes between the three runs.

   ```bash
   for pol in nochunk chunked priority; do
     python bench/sched_sim.py $T --policy $pol $FLAGS ${RATES:+--rates $RATES} | tee results/w19/sim_$pol.jsonl
   done
   ```

   <div class="expect">Eight JSON lines per policy. At the lowest rate, attainment is above 0.9 for all three; at the highest, it is close to 0 and p99 TTFT is hundreds of seconds. The nochunk lines have gap_p99 of seconds; the other two have gap_p99 equal to one full step (about 0.093 s with the defaults).</div>

2. Plot the three policies and compute goodput. The script reads every `sim_*.jsonl` except the budget sweep, plots attainment, p99 TTFT and p99 maximum gap against rate, and prints, for each policy, the highest tested rate with attainment of at least 0.9.

   ```python
   # analysis/plot_sched.py : plot simulator results and report goodput per policy
   import glob, sys
   import pandas as pd
   import matplotlib
   matplotlib.use("Agg")                                  # write files, no window needed
   import matplotlib.pyplot as plt

   d = sys.argv[1] if len(sys.argv) > 1 else "results/w19"
   df = pd.concat([pd.read_json(f, lines=True) for f in sorted(glob.glob(f"{d}/sim_*.jsonl"))
                   if "budget" not in f])
   fig, ax = plt.subplots(1, 3, figsize=(13, 3.8))
   for pol, g in df.groupby("policy"):
       g = g.sort_values("rate")
       ax[0].plot(g.rate, g.attain, "o-", label=pol)
       ax[1].plot(g.rate, g.ttft_p99, "o-", label=pol)
       ax[2].plot(g.rate, g.gap_p99, "o-", label=pol)
   ax[0].axhline(0.9, ls="--", c="gray"); ax[0].set_ylabel("SLO attainment")
   ax[1].set_yscale("log"); ax[1].set_ylabel("p99 TTFT (s)")
   ax[2].set_yscale("log"); ax[2].set_ylabel("p99 max inter-token gap (s)")
   for x in ax:
       x.set_xlabel("request rate (req/s)"); x.grid(alpha=0.3)
   ax[0].legend()
   fig.tight_layout(); fig.savefig(f"{d}/policies.png", dpi=120)
   for col in ["attain", "attain_interactive"]:
       ok = df[df[col] >= 0.9]
       print(f"goodput ({col} >= 0.9):", ok.groupby("policy").rate.max().round(3).to_dict())
   ```

   ```bash
   python analysis/plot_sched.py
   ```

   <div class="expect">Two goodput lines (all requests, interactive only) and results/w19/policies.png with three panels. Attainment curves fall with rate, the no-chunking curve lowest; p99 TTFT rises steeply near the right edge.</div>

3. Sweep the token budget at one rate. Pick a rate near the chunked policy's goodput from Step 2 (0.4 requests/s with the defaults), so that the budget actually matters.

   ```bash
   R=0.4
   for b in 16 32 64 128 256 512 1024; do
     python bench/sched_sim.py $T --budget $b --rates $R $FLAGS
   done | tee results/w19/sim_budget.jsonl
   ```

   <div class="expect">Seven lines. gap_p99 grows roughly in proportion to the budget above N&#42;, and ttft_p50 is high at the smallest budget and nearly flat above it.</div>

4. Plot the budget sweep with N&#42; and the TPOT-safe budget from your calibration marked as vertical lines.

   ```python
   # analysis/plot_budget.py : the token-budget sweep, with N* and the TPOT-safe budget marked
   import json, sys
   import pandas as pd
   import matplotlib
   matplotlib.use("Agg")
   import matplotlib.pyplot as plt

   d = sys.argv[1] if len(sys.argv) > 1 else "results/w19"
   df = pd.read_json(f"{d}/sim_budget.jsonl", lines=True).sort_values("budget")
   cal = json.load(open(f"{d}/calibration.json"))["predictions"]
   fig, ax = plt.subplots(1, 2, figsize=(10, 3.8))
   ax[0].plot(df.budget, df.ttft_p50, "o-", label="p50 TTFT")
   ax[0].plot(df.budget, df.gap_p99, "s-", label="p99 max gap")
   ax[0].set_yscale("log"); ax[0].set_ylabel("seconds")
   ax[1].plot(df.budget, df.attain, "o-", label="all"); ax[1].plot(df.budget, df.attain_interactive, "s-", label="interactive")
   ax[1].set_ylabel("SLO attainment")
   for x in ax:
       x.set_xscale("log", base=2); x.set_xlabel("token budget per step"); x.grid(alpha=0.3)
       x.axvline(cal["n_star"], ls="--", c="gray"); x.axvline(cal["budget_from_tpot"], ls=":", c="gray")
       x.legend()
   fig.suptitle(f"rate {df.rate.iloc[0]} req/s; dashed: N* = {cal['n_star']}, dotted: TPOT-safe budget = {cal['budget_from_tpot']}")
   fig.tight_layout(); fig.savefig(f"{d}/budget.png", dpi=120)
   print(df[["budget", "attain", "attain_interactive", "ttft_p50", "tpot_p99", "gap_p99"]].to_string(index=False))
   ```

   ```bash
   python analysis/plot_budget.py
   ```

   <div class="expect">A table of the seven budgets and results/w19/budget.png. Attainment rises steeply from the smallest budget, peaks between the two vertical lines, and slowly falls beyond the dotted one.</div>

5. See who pays for priority. Dump per-request results for `chunked` and `priority` at the same rate and compare the two classes.

   ```bash
   for pol in chunked priority; do
     python bench/sched_sim.py $T --policy $pol --rates $R $FLAGS --dump results/w19/cls > /dev/null
   done
   python -c "
   import pandas as pd
   for p in ['chunked', 'priority']:
       d = pd.read_csv(f'results/w19/cls_{p}_r$R.csv')
       print(p, 'TTFT p50/p99 by class:', d.groupby('cls').ttft.quantile([.5, .99]).unstack().round(2).to_dict('index'),
             'attainment by class:', d.groupby('cls').good.mean().round(3).to_dict())"
   ```

   <div class="expect">Under priority, class 0 (interactive) gets lower TTFT than under chunked, and class 1 (batch) gets higher TTFT, but class 1 still meets its looser target.</div>

6. Answer questions (a) to (d) in `notes/w19.md`, with the numbers from your runs and one sentence of reasoning each.

## Check your result

- Attainment must fall, and p99 TTFT must rise, as the rate grows, for every policy. A curve that goes the other way means a bug or a changed default between runs.
- Under `chunked` and `priority`, gap_p99 should equal one full step: c + budget / pp_tps (2 ms + 128/1,400 s ≈ 93 ms with the defaults). Under `nochunk` it should be seconds.
- The collapse of attainment (below 0.1) should happen near the compute ceiling `lam_compute` from Lab 19.1, not near `lam_kv`, if compute binds on your hardware.
- Goodput should land well below `lam_compute`; a ratio of roughly 0.3 to 0.6 is typical, lower for burstier traces.
- In the budget sweep, the best budget must lie above N&#42;, and budgets above the TPOT-safe value must show tpot_p99 above your TPOT target.

## Worked solution

The complete code is the two plotting scripts of Steps 2 and 4 and the commands of Steps 1 to 5. **Actual results** below come from `traces/synth.csv` (the Lab 19.1 generator with its default seed) and the simulator's default entry-tier parameters; your numbers will differ.

**Step 2 output and figure.**

```text
goodput (attain >= 0.9): {'chunked': 0.3, 'nochunk': 0.2, 'priority': 0.4}
goodput (attain_interactive >= 0.9): {'chunked': 0.3, 'nochunk': 0.2, 'priority': 0.4}
```

| Rate (req/s) | nochunk attain | chunked attain | priority attain | nochunk gap p99 (s) |
|---|---|---|---|---|
| 0.1 | 0.971 | 0.985 | 0.991 | 5.31 |
| 0.3 | 0.882 | 0.931 | 0.965 | 7.30 |
| 0.4 | 0.829 | 0.894 | 0.941 | 7.84 |
| 0.5 | 0.749 | 0.829 | 0.894 | 9.17 |
| 0.8 | 0.128 | 0.410 | 0.531 | 5.32 |
| 1.0 | 0.031 | 0.056 | 0.130 | 4.95 |

**Step 4 output.**

```text
 budget  attain  attain_interactive  ttft_p50  tpot_p99  gap_p99
     16   0.544               0.349     6.525     0.023    0.024
     32   0.875               0.822     1.691     0.025    0.026
     64   0.897               0.854     1.548     0.048    0.048
    128   0.894               0.848     1.502     0.093    0.093
    256   0.869               0.827     1.484     0.128    0.185
    512   0.854               0.811     1.494     0.136    0.368
   1024   0.844               0.800     1.532     0.139    0.733
```

**Step 5 output** (rate 0.4): under `chunked`, TTFT p50 was 1.51 s for interactive and 1.48 s for batch requests; under `priority`, 1.15 s for interactive and 2.03 s for batch (p99 12.0 s and 23.7 s). Interactive attainment rose from 0.848 to 0.916; batch attainment stayed at 1.0 because its 40 s TTFT target has slack.

**Answers, with the reasoning.**

1. **(a) Goodput.** No chunking 0.2, chunked 0.3 and priority 0.4 requests/s, measured on a grid of 0.1 requests/s (a finer grid would refine these). Chunking helps because decodes no longer stall behind prompts, which keeps TPOT under target. Priority helps further because it moves interactive prefills ahead of batch prefills that can afford to wait; batch requests pay with higher TTFT but stay inside their looser SLO.
2. **(b) The no-chunking gap.** It settles at several seconds (5 to 9 s) at every rate, and does not shrink at low load. Under `nochunk`, one step processes the entire prompt of every request being prefilled, so a burst of arrivals turns into one huge step: a single 4,000-token prompt alone takes 2 ms + 4,000/1,400 s ≈ 2.9 s, and two or three prompts from one burst take 5 to 9 s. The upper bound is the admission limit: at most 0.95 × 16,000 = 15,200 prompt tokens can be admitted, which is a step of about 10.9 s. At overload the gap even falls a little, because the cache is full of running requests and fewer new prompts are admitted per step.
3. **(c) Best budget versus N&#42;.** The best budgets were 64 and 128 tokens (attainment 0.897 and 0.894), between N&#42; ≈ 25 and the TPOT-safe budget of 137. Below N&#42; (16 tokens) the steps cannot get shorter than the 20 ms weight floor, so prompts just take more steps: p50 TTFT jumps to 6.5 s. Above 137, every step is longer than the 100 ms TPOT target allows (tpot_p99 0.128 s at 256), so attainment falls. The best point is therefore a few times N&#42;, capped by the TPOT rule.
4. **(d) Ceilings.** Lab 19.1 predicted a compute ceiling of about 0.96 requests/s and a KV ceiling of about 2.4. Attainment collapsed (below 0.1) between 0.8 and 1.0 requests/s, at the compute ceiling, and preemptions stayed near zero (at most 2 per run), confirming that KV did not bind. Goodput (0.3 to 0.4) is only 30 to 40 percent of the compute ceiling, lower than the roughly one half that Lesson 19.9 found for Poisson arrivals with fixed lengths, because this trace is bursty (inter-arrival CV 1.41) and its lengths vary widely (CV about 1), the two effects the M/G/1 formula of Lesson 19.8 warns about.

## Common mistakes

- **Comparing policies run with different flags.** If `FLAGS` or the trace changes between the three runs, the comparison is meaningless. Run all three in one loop, as in Step 1.
- **Reading goodput off a coarse grid as if it were exact.** With rates 0.1 apart, goodput is known only to within 0.1. Add rates around the crossing (for example 0.32, 0.35, 0.38) before quoting a precise number.
- **Sweeping the budget at a rate where nothing happens.** At very low load, all budgets look alike; at heavy overload, all fail. Sweep near the knee.
- **Judging priority by overall attainment only.** Priority moves latency from one class to another. Always look at both classes (Step 5).
- **Forgetting the log scale.** TTFT spans three orders of magnitude between low load and overload; on a linear axis the knee is invisible.
