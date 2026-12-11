---
course: "ml-systems"
week: 23
kind: "lab"
order: 5
title: "Compare measurement and simulation"
minutes: 20
summary: "Calibrate the simulator with your own measurements, put every configuration on one miss-rate versus throughput plot, and write down what the comparison says about deadline-aware GPU sharing."
covers:
  - "Calibrating C, K, slowdown and co-run progress from Labs 1 to 3"
  - "One table and one scatter plot of all measured and simulated configurations"
  - "The three week questions and a first Direction A note"
needs:
  - "Any machine with Python 3.10+, pandas and matplotlib (CPU only)"
  - "Results from Labs 1 to 3 if you have a GPU; CPU-only students use simulation alone"
  - "The simulator from Lab 4"
  - "About 60 minutes"
chapters:
  - { t: "0:00", title: "The deliverable: one plot, one table, three answers" }
  - { t: "2:00", title: "Calibrating the simulator from your measurements" }
  - { t: "6:00", title: "Simulating the measured configurations" }
  - { t: "9:00", title: "The analysis script and the plot" }
  - { t: "13:00", title: "Where measurement and model disagree" }
  - { t: "16:30", title: "Writing the Direction A note" }
---

## The problem

Labs 1 to 3 produced measurements; Lab 4 produced a model. Neither is convincing alone. A measurement without a model cannot be extrapolated, and a model without a measurement may be wrong. This lab joins them: you calibrate the simulator of [Lab 4](../lab04-sharing-simulator/) with your measured numbers, simulate the configurations you measured, and plot both on the trade-off that defines the week (deadline misses against best-effort throughput, [Lesson 23.1](../l01-why-share-a-gpu/)).

Deliverables:

- `results/w23/summary.csv` and `results/w23/tradeoff.png` (x: BE throughput relative to alone; y: LC miss rate; one point per configuration, measured and simulated).
- `notes/w23.md` with the plot, the table, and answers to the three week questions:
  1. How many times its alone response time did the LC job take under time slicing, compared with the 2x estimate?
  2. Did stream priority help more with the GEMM or the GEMV background, and why?
  3. How much BE throughput did the slack gate keep relative to the yield gate at the 66 ms deadline, and did the simulator predict it?
- One paragraph on what the results imply for research Direction A ([Lesson 23.9](../l09-delay-tolerance-direction-a/)).

## Before you start

You need `bench/gpu_share/sim_share.py` from Lab 4 and, if you have a GPU, the JSON files from Labs 1 to 3. Check what is there:

```bash
cd mlsys-testbed
ls results/w23/
python3 -c "import pandas, matplotlib; print(pandas.__version__, matplotlib.__version__)"
```

CPU-only and Apple Silicon students: you have no measured files. Skip step 1, use the lesson defaults (C = 8, K = 1.5, S = 1.8, RBE = 0.6) in step 2, and answer the questions from the simulation and the lessons' derivations.

## Steps

1. **Calibrate the simulator.** Save this as `analysis/calibrate.py`. It reads your measurements and prints the four simulator inputs. C and K come from Lab 1. The slowdown s comes from a co-running run (MPS if you have it, otherwise one process at equal priority). The BE progress rate while co-running, r<sub>BE</sub>, follows from the BE throughput of the one-process run: if the LC job co-runs for s·C of every period T, then relative BE throughput = 1 − (s·C/T)(1 − r<sub>BE</sub>), which we solve for r<sub>BE</sub>.

   ```python
   """Derive simulator inputs C, K, s and rbe from Labs 1 to 3 (prints shell assignments)."""
   import json, os
   R = "results/w23"
   L = lambda f: json.load(open(f"{R}/{f}.json"))["summary"] if os.path.exists(f"{R}/{f}.json") else None
   alone, be_alone = L("lc-alone"), L("be-alone-gemm")
   C = alone["exec_p50_ms"]                              # exclusive time of the LC job (ms)
   K = 1000.0 / be_alone["be_iter_per_s"]                # one BE kernel (ms)
   T = 1000.0 / 30.0                                     # LC period (ms)
   co = L("c-lc") or L("b-same")                         # a co-running configuration
   s, rbe = 1.8, 0.6                                     # fall back to the lesson defaults
   if co:
       s = max(1.0, co["exec_p50_ms"] / C)               # slowdown of the LC job while co-running
       be = L("b-same")                                  # one-process run: BE rate covers the same 60 s
       if be and be["be_iter_per_s"]:
           rel = be["be_iter_per_s"] / be_alone["be_iter_per_s"]
           # rel = 1 - (s*C/T) * (1 - rbe)  =>  solve for rbe
           rbe = min(1.0, max(0.0, 1 - (1 - rel) * T / (s * C)))
   print(f"C={C:.2f}; K={K:.2f}; S={s:.2f}; RBE={rbe:.2f}")
   ```

   ```bash
   python3 analysis/calibrate.py
   ```

   <div class="expect">One line such as C=...; K=...; S=...; RBE=... with your numbers: C a few milliseconds, K about 1.3 ms or more, S between 1 and 2, RBE between 0 and 1. Copy it into your shell and into notes/w23.md.</div>

2. **Simulate the configurations you measured.** Save this as `bench/gpu_share/sim_matched.sh`. It simulates time slicing and co-running at one period, and the two gates at 16, 33.3 and 66 ms. For the gates it multiplies K by the chunk size, because the harness's gate waits for up to a whole chunk of queued BE kernels ([Lab 3](../lab03-mps-and-gates/), step 4).

   ```bash
   # Simulate the measured configurations. C, K, S and RBE come from analysis/calibrate.py (step 1).
   C=${C:-8}; K=${K:-1.5}; S=${S:-1.8}; RBE=${RBE:-0.6}; CHUNK=${CHUNK:-8}
   KQ=$(python3 -c "print($K * $CHUNK)")    # the gate waits for a whole queued chunk of BE kernels
   SIM="python3 bench/gpu_share/sim_share.py --C $C --s $S --rbe $RBE"
   {
     $SIM --policy timeslice --K $K --Dmin 33.3 --Dmax 33.3
     $SIM --policy corun --K $K --Dmin 33.3 --Dmax 33.3
     for D in 16 33.3 66; do
       $SIM --policy yield --K $KQ --Dmin $D --Dmax $D
       $SIM --policy slack --K $KQ --Dmin $D --Dmax $D
     done
   } > results/w23/sim-matched.jsonl
   cat results/w23/sim-matched.jsonl
   ```

   ```bash
   eval "$(python3 analysis/calibrate.py)"    # CPU-only: skip this line to use the defaults
   C=$C K=$K S=$S RBE=$RBE bash bench/gpu_share/sim_matched.sh
   ```

   <div class="expect">Eight JSON lines: timeslice, corun, and a yield and slack pair for each of the three deadlines.</div>

3. **Build the table and the plot.** Save this as `analysis/analyze.py`. It lists every measured configuration it finds (skipping missing files), adds the simulated ones, writes `summary.csv` and draws the scatter plot. BE throughput is relative to the matching alone run; slowdown is the LC execution time relative to C.

   ```python
   """Collect results/w23/*.json and sim-matched.jsonl into one table and one scatter plot."""
   import json, os, sys
   import pandas as pd
   import matplotlib
   matplotlib.use("Agg")
   import matplotlib.pyplot as plt

   R = sys.argv[1] if len(sys.argv) > 1 else "results/w23"

   def summ(name):
       """Summary dict of one run, or None if the file does not exist."""
       path = os.path.join(R, name)
       return json.load(open(path))["summary"] if os.path.exists(path) else None

   # label, file with the LC record, file with the BE rate, BE-alone baseline
   CONFIGS = [
       ("(a) time slicing, 2 processes", "a-lc.json", "a-be.json", "be-alone-gemm.json"),
       ("(b) one process, same priority", "b-same.json", "b-same.json", "be-alone-gemm.json"),
       ("(b) one process, LC priority", "b-prio.json", "b-prio.json", "be-alone-gemm.json"),
       ("(b) LC priority, GEMV background", "b-prio-gemv.json", "b-prio-gemv.json", "be-alone-gemv.json"),
       ("(c) MPS, BE priority 1", "c-lc.json", "c-be.json", "be-alone-gemm.json"),
       ("(c) MPS, BE capped at 50%", "c50-lc.json", "c50-be.json", "be-alone-gemm.json"),
   ]
   for d in (16, 33, 66):
       for g in ("yield", "slack"):
           CONFIGS.append((f"(d) {g} gate, D={d}", f"d-{g}-{d}.json", f"d-{g}-{d}.json", "be-alone-gemm.json"))

   alone = summ("lc-alone.json")
   rows = []
   for label, lc, be, base in CONFIGS:
       s_lc, s_be, s_base = summ(lc), summ(be), summ(base)
       if s_lc is None:
           print(f"skip {label}: {lc} not found"); continue
       rel = None
       if s_be and s_base and s_be.get("be_iter_per_s") and s_base.get("be_iter_per_s"):
           rel = s_be["be_iter_per_s"] / s_base["be_iter_per_s"]
       rows.append({"config": label, "source": "measured", "miss_rate": s_lc["miss_rate"],
                    "p99_ms": s_lc["p99_ms"], "start_p99_ms": s_lc.get("start_p99_ms"),
                    "slowdown": (s_lc["exec_p50_ms"] / alone["exec_p50_ms"]) if alone and s_lc.get("exec_p50_ms") else None,
                    "be_rel": rel})

   sim_path = os.path.join(R, "sim-matched.jsonl")
   if os.path.exists(sim_path):
       for line in open(sim_path):
           d = json.loads(line)
           rows.append({"config": f"sim {d['policy']} (K={d['K']}, D={d['Dmin']}-{d['Dmax']})", "source": "simulated",
                        "miss_rate": d["miss_rate"], "p99_ms": d["p99_ms"], "start_p99_ms": None,
                        "slowdown": None, "be_rel": d["be_share"]})

   df = pd.DataFrame(rows)
   if df.empty:
       sys.exit("no results found in " + R)
   if alone:
       print(f"LC alone: p50 response {alone['p50_ms']:.2f} ms, exec p50 {alone['exec_p50_ms']:.2f} ms")
   print(df.to_string(index=False, float_format=lambda v: f"{v:.3f}"))
   df.to_csv(os.path.join(R, "summary.csv"), index=False)

   fig, ax = plt.subplots(figsize=(7, 4.5))
   for src, mark in (("measured", "o"), ("simulated", "x")):
       sub = df[(df.source == src) & df.be_rel.notna()]
       ax.scatter(sub.be_rel, sub.miss_rate, marker=mark, label=src)
       for i, (_, r) in enumerate(sub.iterrows()):          # stagger labels so overlapping points stay readable
           ax.annotate(r.config, (r.be_rel, r.miss_rate), fontsize=6, xytext=(4, 4 + 8 * (i % 4)), textcoords="offset points")
   ax.set_xlabel("BE throughput relative to running alone")
   ax.set_ylabel("LC deadline-miss rate")
   ax.set_title("Week 23: deadline misses versus best-effort throughput")
   ax.legend(); fig.tight_layout()
   fig.savefig(os.path.join(R, "tradeoff.png"), dpi=150)
   print("wrote", os.path.join(R, "summary.csv"), "and", os.path.join(R, "tradeoff.png"))
   ```

   ```bash
   python3 analysis/analyze.py results/w23
   ```

   <div class="expect">A "skip" line for each configuration you did not run, then a table with one row per measured and simulated configuration, and "wrote results/w23/summary.csv and results/w23/tradeoff.png".</div>

4. **Compare measurement with simulation, configuration by configuration.** For each gate and deadline, put the measured and simulated miss rate and BE throughput side by side in `notes/w23.md`. Mark every pair that disagrees by more than a factor of two in miss rate or 0.1 in BE throughput, and name the simplification that explains it (fixed slowdown, no bandwidth model, no host jitter, chunk draining).

   ```bash
   python3 -c "
   import pandas as pd
   d = pd.read_csv('results/w23/summary.csv')
   print(d[['config','source','miss_rate','be_rel']].to_markdown(index=False))" >> notes/w23.md
   ```

   <div class="expect">A Markdown table appended to notes/w23.md (pandas needs the tabulate package for to_markdown; if it is missing, use to_string instead).</div>

5. **Write the answers and the Direction A paragraph.** Add the plot to `notes/w23.md`, then answer the three questions with your numbers (Questions 1 and 2 come from Lab 2, Question 3 from Lab 3 plus step 2 here). End with a paragraph on Direction A: does knowing the tolerance buy BE throughput on your hardware, and where did the simple slack rule fail?

   ```bash
   echo '![trade-off](../results/w23/tradeoff.png)' >> notes/w23.md
   ```

   <div class="expect">notes/w23.md now holds the calibration line, the plot link, the comparison table, three answered questions and one Direction A paragraph.</div>

## Check your result

- **Every point lies on the trade-off.** No configuration should beat "alone" on both axes: BE throughput relative to alone must be at most about 1, and misses at least 0.
- **Yield sits left of slack.** At every deadline, the yield gate's BE throughput should be at or below the slack gate's, in measurement and in simulation.
- **Misses fall with the deadline.** For both gates, the miss rate at 66 ms must be at most the rate at 33 ms, which must be at most the rate at 16 ms.
- **Calibrated S is plausible.** S between 1 and about 2.5 is typical; a value above 3 means the co-running run had a third competitor or the BE job was bandwidth-heavy (the GEMV).
- **The model explains the direction, not the decimals.** If measurement and simulation agree on which configuration is better at each deadline, the model is doing its job.

## Worked solution

The finished code is `analysis/calibrate.py`, `bench/gpu_share/sim_matched.sh` and `analysis/analyze.py` above. We ran the simulation path on a CPU with the lesson defaults (C = 8 ms, K = 1.5 ms, S = 1.8, RBE = 0.6, chunk 8, so the gates see K = 12 ms) and no measured files. This is model output, not a measurement:

```text
                            config    source  miss_rate  p99_ms start_p99_ms slowdown  be_rel
sim timeslice (K=1.5, D=33.3-33.3) simulated      0.000  23.700         None     None   0.729
    sim corun (K=1.5, D=33.3-33.3) simulated      0.000  20.460         None     None   0.825
   sim yield (K=12.0, D=16.0-16.0) simulated      0.340  21.440         None     None   0.757
   sim slack (K=12.0, D=16.0-16.0) simulated      0.340  21.440         None     None   0.757
   sim yield (K=12.0, D=33.3-33.3) simulated      0.000  21.440         None     None   0.757
   sim slack (K=12.0, D=33.3-33.3) simulated      0.000  20.460         None     None   0.825
   sim yield (K=12.0, D=66.0-66.0) simulated      0.000  21.440         None     None   0.757
   sim slack (K=12.0, D=66.0-66.0) simulated      0.000  20.460         None     None   0.825
```

Reading it, in steps:

1. **At 33.3 and 66 ms the slack gate co-runs every job.** 1.3 × 8 × 1.8 = 18.7 ms fits, so it reaches 0.825 against yield's 0.757: the slack gate keeps 0.825 / 0.757 ≈ 1.09 times the BE throughput of yield with no misses. That is the simulator's prediction for Question 3.
2. **At 16 ms both gates miss 34% of jobs.** The slack rule says co-running does not fit (18.7 > 16), so it yields. But yielding waits for up to a full chunk of 8 × 1.5 = 12 ms of queued BE kernels, and 8 + 12 = 20 ms > 16 ms. The model reproduces the blocking problem of Lab 3: at tight deadlines, a gate without a fine chunk cannot help.
3. **Time slicing is the worst point at 33.3 ms** (0.729, p99 23.7 ms): it pays switch costs and gives no priority, as Lesson 23.3 predicted.

How to answer with measurements (derived from the lessons, since we did not run the GPU part):

1. **Question 1.** Read exec p50 of `a-lc` over C. Lesson 23.3's formula predicts about 2x for C much longer than the slice and somewhat less for C of a few slices. If yours is near 2, the slicer alternates fairly.
2. **Question 2.** Compare b-same with b-prio for each background. Priority should cut p99 sharply with the GEMM (short thread blocks yield SMs quickly) and much less with the GEMV (bandwidth is shared regardless of priority).
3. **Question 3.** Compare `d-slack-66` with `d-yield-66` for BE throughput. If the measured ratio is close to the simulated one (about 1.09 at the defaults; recompute with your calibration), the fixed-slowdown model is adequate at loose deadlines. If the measured ratio is larger, your co-run progress RBE is higher than calibrated; if smaller, co-running slows BE work more than the model assumes.

A model Direction A paragraph: "On this GPU, a gate that knows the LC job's tolerance kept X times the BE throughput of an as-soon-as-possible gate at a 66 ms deadline with no added misses, matching the simulator's 1.09 within Y. At 16 ms neither gate helped, because the BE work queued ahead of each LC job (up to 8 kernels) already exceeded the slack. A tolerance-aware scheduler therefore needs two controls, not one: whether to co-run, and how much BE work may be queued (Q<sub>max</sub> from Lesson 23.8). The next experiment is the open problem on time-varying tolerance: drive D from a sawtooth trace and compare fixed and tolerance-aware gates at equal miss rate."

## Common mistakes

- **Comparing a measured point with a simulated point at different inputs.** A simulation with the default C = 8 ms says little about a GPU where C = 3 ms. Fix: always run step 2 with your calibration.
- **Forgetting chunk draining in the model.** Simulating the gates with K instead of chunk × K makes them look far better than the harness can be. Fix: keep `CHUNK` equal to the `--be-chunk` you used.
- **Calibrating s from the GEMV run.** The bandwidth-bound background gives a much larger slowdown than the GEMM configurations you simulate. Fix: calibrate from the GEMM runs and treat the GEMV as a separate case.
- **Trusting the two-process BE rates.** In (a) and (c) the BE process ran partly alone, so its relative throughput is an upper bound. Fix: say so next to those points, or prefer one-process runs for throughput claims.
- **Plotting p99 instead of misses.** Lesson 23.9 showed that a slack-aware policy can have a higher p99 and fewer misses. Fix: keep miss rate on the y-axis, and report p99 only in the table.
