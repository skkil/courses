---
course: "ml-systems"
week: 23
kind: "lab"
order: 4
title: "Simulate four sharing policies"
minutes: 20
summary: "Build a small simulator of yield, time slicing, co-running and a slack-aware gate, reproduce the table from Lesson 23.9, and sweep kernel length and tolerance to see when knowing the slack pays."
covers:
  - "A standard-library simulator of four GPU sharing policies"
  - "Reproducing and sanity-checking the Lesson 23.9 table"
  - "Sweeping best-effort kernel length and deadline tolerance"
needs:
  - "Any machine with Python 3.10+ (CPU only, standard library)"
  - "Your C and K from Lab 1, or C = 8 ms and K = 1.5 ms if you have no GPU"
  - "About 45 minutes"
chapters:
  - { t: "0:00", title: "Why simulate, and what the model leaves out" }
  - { t: "2:00", title: "Walking through sim_share.py" }
  - { t: "7:00", title: "Reproducing the table and checking it by hand" }
  - { t: "11:00", title: "Running with your own C and K" }
  - { t: "13:00", title: "Sweeping kernel length and tolerance" }
  - { t: "17:00", title: "What the sweep says about slack-aware gates" }
---

## The problem

[Lesson 23.9](../l09-delay-tolerance-direction-a/) showed a table in which a slack-aware gate got most of the throughput of co-running with nearly the miss rate of yielding. That table came from a deliberately simple model. In this lab you build that model, check it, and push it into regimes the table did not cover: long best-effort (BE) kernels and long tolerances.

The simulator models one latency-critical (LC) job per period. For each job it draws an execution time C (log-normal jitter around the median) and a tolerated delay D (uniform between two bounds), then applies one of four policies from [Lesson 23.2](../l02-interference-model/):

| Policy | LC response r | BE time per period |
|---|---|---|
| yield | wait for the BE kernel in flight, then C | T − C |
| timeslice | residual slice + C + alternating BE slices (Lesson 23.3 formula) | T − C − switch costs |
| corun | s · C | (T − sC) + r<sub>BE</sub> · sC |
| slack | corun if 1.3 · median C · s ≤ D, else yield | as the chosen policy |

Deliverables: `bench/gpu_share/sim_share.py`, `results/w23/sim.jsonl` (the four policies with your C and K), `results/w23/sim_sweep.jsonl`, and a paragraph in `notes/w23.md` answering:

**For which combinations of kernel length and tolerance does the slack-aware gate beat both yield and co-run, and where does its simple rule break?**

## Before you start

You need Python 3.10 or later; the simulator uses only the standard library. Take C and K from `notes/w23.md` (Lab 1). Without a GPU, use C = 8 ms and K = 1.5 ms, the values of the lessons.

```bash
cd mlsys-testbed
mkdir -p bench/gpu_share results/w23
python3 --version
```

## Steps

1. **Write the simulator.** Save the code below as `bench/gpu_share/sim_share.py`. Each loop iteration is one LC job; the fixed random seed makes runs reproducible. The output line includes the parameters, so sweep results stay self-describing.

   ```python
   import argparse, json, math, random
   p = argparse.ArgumentParser()
   p.add_argument("--policy", default="yield")      # yield | timeslice | corun | slack
   p.add_argument("--C", type=float, default=8.0)   # LC exclusive time per job (ms), median
   p.add_argument("--T", type=float, default=33.3)  # LC period (ms)
   p.add_argument("--Dmin", type=float, default=33.3)  # per-job tolerated delay is drawn
   p.add_argument("--Dmax", type=float, default=33.3)  # uniformly from [Dmin, Dmax] (ms)
   p.add_argument("--K", type=float, default=1.5)   # BE kernel length (ms), non-preemptible
   p.add_argument("--q", type=float, default=2.0)   # time slice (ms)
   p.add_argument("--sw", type=float, default=0.1)  # context switch cost (ms)
   p.add_argument("--s", type=float, default=1.8)   # LC slowdown when co-running with BE
   p.add_argument("--rbe", type=float, default=0.6) # BE progress rate while co-running
   p.add_argument("--jobs", type=int, default=20000)
   a = p.parse_args()
   rng, miss, be, resp = random.Random(1), 0, 0.0, []
   for _ in range(a.jobs):
       C = a.C * math.exp(rng.gauss(0, 0.15))        # execution-time jitter
       D = rng.uniform(a.Dmin, a.Dmax)               # tolerance of this job
       pol = a.policy
       if pol == "slack":                            # co-run only if the slowed job still fits
           pol = "corun" if 1.3 * a.C * a.s <= D else "yield"
       if pol == "yield":                            # BE gated: wait for the kernel in flight
           r = rng.uniform(0, a.K) + C; be_t = a.T - C
       elif pol == "timeslice":                      # alternate equal slices with BE
           n = math.ceil(C / a.q)
           r = rng.uniform(0, a.q) + C + (n - 1) * (a.q + 2 * a.sw) + a.sw
           be_t = a.T - C - 2 * n * a.sw
       else:                                         # corun: spatial sharing, mutual slowdown
           r = C * a.s; be_t = (a.T - r) + a.rbe * r
       resp.append(r); miss += r > D; be += be_t
   resp.sort()
   print(json.dumps({"policy": a.policy, "C": a.C, "K": a.K, "Dmin": a.Dmin, "Dmax": a.Dmax,
                     "s": a.s, "miss_rate": round(miss / a.jobs, 4),
                     "p99_ms": round(resp[int(0.99 * a.jobs)], 2),
                     "be_share": round(be / (a.jobs * a.T), 3)}))
   ```

   <div class="expect">python3 bench/gpu_share/sim_share.py prints one JSON line for the yield policy with the default parameters, in well under a second.</div>

2. **Reproduce the Lesson 23.9 table.** Use C = 8 ms, K = 1.5 ms and tolerances uniform on 10 to 60 ms.

   ```bash
   for p in yield timeslice corun slack; do
     python3 bench/gpu_share/sim_share.py --policy $p --C 8 --K 1.5 --Dmin 10 --Dmax 60
   done | tee results/w23/sim-lesson.jsonl
   ```

   <div class="expect">Four lines matching the lesson: yield miss 0.0024 and be_share 0.757; timeslice 0.1376 and 0.729; corun 0.0944 and 0.825; slack 0.0043 and 0.813.</div>

3. **Check two numbers by hand.** A simulator you cannot check is a simulator you cannot trust. Compute the expected BE share for yield and corun, and the corun miss rate, directly from the model.

   ```bash
   python3 - <<'EOF'
   import math, random
   T, C, s, rbe = 33.3, 8.0, 1.8, 0.6
   print("yield BE share  ~", round((T - C) / T, 3))
   print("corun BE share  ~", round((T - s * C + rbe * s * C) / T, 3))
   r, N, acc = random.Random(5), 200000, 0.0
   for _ in range(N):                     # P(D < s*C) with D ~ U(10, 60) and jittered C
       x = s * C * math.exp(r.gauss(0, 0.15)); acc += min(max(x - 10, 0), 50) / 50
   print("corun miss rate ~", round(acc / N, 3))
   EOF
   ```

   <div class="expect">About 0.760, 0.827 and 0.091: within a few thousandths of the simulator's 0.757, 0.825 and 0.094 (the small gaps come from jitter and sampling).</div>

4. **Run the four policies with your own numbers.** Replace 8 and 1.5 with your C and K. Keep the tolerance range of your choice; 10 to 60 ms is a reasonable start for a 30 Hz loop.

   ```bash
   C=8; K=1.5     # replace with your Lab 1 values
   for p in yield timeslice corun slack; do
     python3 bench/gpu_share/sim_share.py --policy $p --C $C --K $K --Dmin 10 --Dmax 60
   done | tee results/w23/sim.jsonl
   ```

   <div class="expect">Four JSON lines in results/w23/sim.jsonl. With a smaller C than 8 ms, every policy misses less and the BE shares rise.</div>

5. **Sweep kernel length and tolerance.** Save this as `bench/gpu_share/sweep.sh`. It crosses two kernel lengths (the 512-row and 4,096-row GEMMs of Lab 1) with three tolerance ranges: a fixed one-period deadline, a mixed 10 to 60 ms range, and the long tolerances of an action-chunking policy.

   ```bash
   # K: BE kernel length (ms); tolerance ranges in ms as Dmin:Dmax
   for K in 1.5 10.7; do
     for R in 33.3:33.3 10:60 100:300; do
       for p in yield timeslice corun slack; do
         python3 bench/gpu_share/sim_share.py --policy $p --C 8 --K $K --Dmin ${R%:*} --Dmax ${R#*:}
       done
     done
   done > results/w23/sim_sweep.jsonl
   ```

   ```bash
   bash bench/gpu_share/sweep.sh
   python3 -c "
   import json
   for l in open('results/w23/sim_sweep.jsonl'):
       d = json.loads(l)
       print(f\"K={d['K']:5} D=[{d['Dmin']},{d['Dmax']}] {d['policy']:9} miss={d['miss_rate']:.4f} p99={d['p99_ms']:6} be={d['be_share']}\")"
   ```

   <div class="expect">24 lines. With fixed 33.3 ms or 100 to 300 ms tolerances nothing misses and slack equals corun. With 10 to 60 ms, slack is the best compromise at K = 1.5 but not at K = 10.7.</div>

## Check your result

- **Yield's BE share does not depend on K or D.** In this model yield always gives BE work T − C per period. If yours varies, the parameters did not reach the simulator.
- **Time slicing never improves with K.** The model's time-slice policy ignores K, so its rows repeat across kernel lengths.
- **Slack never beats corun on BE share.** It chooses between corun and yield per job, so its share lies between theirs.
- **Long tolerances remove all misses.** With D from 100 to 300 ms, every policy's response (at most about 24 ms) fits, so slack co-runs every job.
- **Hand checks agree.** Step 3's numbers must agree with the simulator to about 0.005; if not, re-read your copy of the corun or yield lines.

## Worked solution

The finished code is the simulator in step 1 and the sweep in step 5. We ran both on a CPU with exactly the commands shown (C = 8 ms, defaults otherwise, seed 1); these are real outputs of the model, and your numbers will be identical with the same inputs.

The sweep output:

```text
K=  1.5 D=[33.3,33.3] yield     miss=0.0000 p99=  12.2 be=0.757
K=  1.5 D=[33.3,33.3] timeslice miss=0.0000 p99=  23.7 be=0.729
K=  1.5 D=[33.3,33.3] corun     miss=0.0000 p99= 20.46 be=0.825
K=  1.5 D=[33.3,33.3] slack     miss=0.0000 p99= 20.46 be=0.825
K=  1.5 D=[10.0,60.0] yield     miss=0.0024 p99=  12.2 be=0.757
K=  1.5 D=[10.0,60.0] timeslice miss=0.1376 p99=  23.7 be=0.729
K=  1.5 D=[10.0,60.0] corun     miss=0.0944 p99= 20.46 be=0.825
K=  1.5 D=[10.0,60.0] slack     miss=0.0043 p99= 20.37 be=0.813
K=  1.5 D=[100.0,300.0] yield     miss=0.0000 p99=  12.2 be=0.757
K=  1.5 D=[100.0,300.0] timeslice miss=0.0000 p99=  23.7 be=0.729
K=  1.5 D=[100.0,300.0] corun     miss=0.0000 p99= 20.46 be=0.825
K=  1.5 D=[100.0,300.0] slack     miss=0.0000 p99= 20.46 be=0.825
K= 10.7 D=[33.3,33.3] yield     miss=0.0000 p99= 20.24 be=0.757
K= 10.7 D=[33.3,33.3] timeslice miss=0.0000 p99=  23.7 be=0.729
K= 10.7 D=[33.3,33.3] corun     miss=0.0000 p99= 20.46 be=0.825
K= 10.7 D=[33.3,33.3] slack     miss=0.0000 p99= 20.46 be=0.825
K= 10.7 D=[10.0,60.0] yield     miss=0.0716 p99= 20.24 be=0.757
K= 10.7 D=[10.0,60.0] timeslice miss=0.1376 p99=  23.7 be=0.729
K= 10.7 D=[10.0,60.0] corun     miss=0.0944 p99= 20.46 be=0.825
K= 10.7 D=[10.0,60.0] slack     miss=0.0764 p99=  20.5 be=0.813
K= 10.7 D=[100.0,300.0] yield     miss=0.0000 p99= 20.24 be=0.757
K= 10.7 D=[100.0,300.0] timeslice miss=0.0000 p99=  23.7 be=0.729
K= 10.7 D=[100.0,300.0] corun     miss=0.0000 p99= 20.46 be=0.825
K= 10.7 D=[100.0,300.0] slack     miss=0.0000 p99= 20.46 be=0.825
```

How to read it, in steps:

1. **When the tolerance is loose, knowing it is free money.** With a fixed 33.3 ms or a 100 to 300 ms tolerance, all policies meet every deadline, and the slack gate simply co-runs: 0.825 of the GPU for BE work against 0.757 for yield. That is 9% more BE throughput for nothing. An "as soon as possible" scheduler would have yielded and lost it.
2. **When the tolerance is mixed, the slack gate earns its keep.** At K = 1.5 ms and D from 10 to 60 ms, it keeps 0.813 of the GPU (98.5% of corun's 0.825) with a miss rate of 0.43%, against corun's 9.4%. This is the result Lesson 23.9 highlights.
3. **When BE kernels are long, the simple rule breaks.** At K = 10.7 ms, yield itself misses 7.2% of jobs, because a job that yields still waits up to 10.7 ms for the kernel in flight, and C + 10.7 exceeds the tightest tolerances. The slack gate inherits that (7.6%), because its rule 1.3 · C · s ≤ D only asks whether co-running fits and never checks whether yielding fits.
4. **The fix follows from Lesson 23.8.** A better gate compares the tolerance with the blocking term too: yield needs C + K ≤ D, which is the Q<sub>max</sub> = D − s·C − J condition. When neither option fits, the BE work must be chunked more finely (kernel slicing or a smaller `--be-chunk`), not just gated.

The answer for `notes/w23.md`: "The slack-aware gate beats both alternatives when tolerances vary and some are tight, and BE kernels are short relative to the tightest tolerance (K = 1.5 ms, D from 10 to 60 ms: 0.43% misses at 0.813 BE share). With loose tolerances it equals co-running, which is already safe. With long BE kernels (K = 10.7 ms) its rule breaks, because it ignores the blocking of the kernel in flight; the gate must also bound K by Q<sub>max</sub>."

## Common mistakes

- **Reading the model as a measurement.** The simulator assumes a fixed slowdown s and BE progress rate; real interference varies with the kernel mix. Fix: always label sim results as model outputs and compare them with Labs 2 and 3.
- **Changing the seed between policies.** Different seeds draw different jobs, so differences between policies mix with sampling noise. Fix: keep `random.Random(1)` for all runs.
- **Too few jobs for small miss rates.** A 0.2% miss rate is 40 jobs out of 20,000; with 1,000 jobs it is 2, which is noise. Fix: keep `--jobs` at 20,000 or more when comparing rates below 1%.
- **Forgetting that `--C` is the median.** Each job's C is jittered by about 15%, and the slack rule uses the median with a 1.3 safety factor. Fix: pass your measured median execution time, not the p99.
- **Mixing up `be_share` and BE throughput relative to alone.** In the model they are the same thing (the BE job alone would get the whole period); for measurements you divide by the alone rate, as Lab 5 does.
