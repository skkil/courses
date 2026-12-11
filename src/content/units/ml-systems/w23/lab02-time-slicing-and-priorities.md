---
course: "ml-systems"
week: 23
kind: "lab"
order: 2
title: "Measure time slicing and stream priorities"
minutes: 22
summary: "Run the deadline job next to best-effort work as two processes (time slicing) and as one process with stream priorities, and find out how much each delays it and why."
covers:
  - "Response-time ratio under time slicing, against the 2x estimate"
  - "Stream priorities with a compute-bound and a bandwidth-bound neighbour"
  - "Start-delay distributions as the kernel length grows from 0.4 to 11 ms"
needs:
  - "Entry-tier NVIDIA GPU on Linux (needs a GPU); CPU-only: use the timeslice policy in Lab 4"
  - "Lab 1's share.py, C and K values"
  - "Python with numpy and matplotlib for the plot"
  - "About 75 minutes"
chapters:
  - { t: "0:00", title: "The two questions and what the lessons predict" }
  - { t: "2:30", title: "Two processes: the time slicer at work" }
  - { t: "7:00", title: "One process: equal priority, then LC first" }
  - { t: "11:00", title: "GEMM versus GEMV background" }
  - { t: "14:00", title: "Start-delay distributions as kernels grow" }
  - { t: "18:30", title: "Answering the questions" }
---

## The problem

[Lesson 23.3](../l03-time-slicing-stream-priorities/) made two predictions. Between processes, the GPU time-slices fairly, so a long deadline job takes about twice its exclusive time. Within one process, stream priorities let the latency-critical (LC) job's kernels go first when SMs free up, but they never preempt a running kernel and do nothing for memory bandwidth. This lab tests both on your GPU.

You run the LC job from [Lab 1](../lab01-setup-and-baselines/) next to best-effort (BE) work in two configurations:

- **(a)** two processes, so the GPU time-slices between contexts;
- **(b)** one process with two streams, first at equal priority, then with the LC stream at higher priority.

You repeat the informative settings with a GEMV background and with GEMM kernels of 64 and 4,096 rows.

Deliverables: the JSON files under `results/w23/`, a plot `results/w23/start-delay.png`, and answers in `notes/w23.md` to two questions:

1. **How many times its alone response time did the LC job take under time slicing, compared with the 2x estimate?**
2. **Did stream priority help more with the GEMM or with the GEMV background, and why?**

## Before you start

You need Lab 1's results: `results/w23/lc-alone.json`, the `be-alone-*.json` files, and your C and K values in `notes/w23.md`. Check that the GPU is quiet and record the environment again, because driver or clock state may have changed since Lab 1.

```bash
cd mlsys-testbed
ls results/w23/lc-alone.json results/w23/be-alone-gemm.json
nvidia-smi --query-compute-apps=pid,process_name --format=csv
bash env/capture.sh results/w23/env-lab2.txt
```

CPU-only students: skip to [Lab 4](../lab04-sharing-simulator/), where the `timeslice` policy models configuration (a).

## Steps

1. **Run configuration (a): two processes.** Start the BE job in the background for 75 seconds, wait 5 seconds so it reaches steady state, then run the LC job for its 60 seconds. The GPU now alternates between two contexts with no priority.

   ```bash
   S=bench/gpu_share/share.py
   python3 $S --role be --be-kind gemm --seconds 75 --out results/w23/a-be.json &
   sleep 5; python3 $S --role deadline --out results/w23/a-lc.json; wait
   ```

   <div class="expect">Two summary lines print. In a-lc.json, exec_p50_ms is clearly above your C from Lab 1 (often near twice it), and start_p99_ms is above the alone floor by up to about one time slice. In a-be.json, be_iter_per_s is below the alone rate.</div>

2. **Repeat (a) with short and long kernels.** If the time slicer preempts running kernels, the LC start delay should not grow with BE kernel length. Run the 64-row and 4,096-row GEMMs.

   ```bash
   for T in 64 4096; do
     python3 $S --role be --be-kind gemm --be-tokens $T --seconds 75 --out results/w23/a-be-t$T.json &
     sleep 5; python3 $S --role deadline --out results/w23/a-lc-t$T.json; wait
   done
   ```

   <div class="expect">Two more pairs of summaries. Compare start_p99_ms across a-lc-t64, a-lc and a-lc-t4096: under slice-based preemption they stay within about one slice of each other even though K grows about 25 times.</div>

3. **Run configuration (b): one process, two streams.** First give both streams the same priority, then make the LC stream higher (in PyTorch, a lower number means a higher priority).

   ```bash
   python3 $S --role both --prio-dl 0 --prio-be 0 --out results/w23/b-same.json
   python3 $S --role both --prio-dl -5 --prio-be 0 --out results/w23/b-prio.json
   ```

   <div class="expect">Both runs print one summary with an LC part (miss_rate, p99_ms) and a BE rate. b-prio should show a lower p99_ms and start_p99_ms than b-same.</div>

4. **Repeat (b) with the GEMV background and with kernel lengths.** The GEMV reads 1.9 GB per kernel and uses few SMs' worth of compute, so it competes for bandwidth rather than SMs. The long GEMM tests how long the LC job waits for running blocks.

   ```bash
   python3 $S --role both --prio-dl -5 --prio-be 0 --be-kind gemv --out results/w23/b-prio-gemv.json
   python3 $S --role both --prio-dl 0 --prio-be 0 --be-kind gemv --out results/w23/b-same-gemv.json
   for T in 64 4096; do
     python3 $S --role both --prio-dl -5 --prio-be 0 --be-tokens $T --out results/w23/b-prio-t$T.json
   done
   ```

   <div class="expect">With the GEMV, the gap between b-same-gemv and b-prio-gemv is smaller than between b-same and b-prio, and exec_p50_ms stays above C even with priority.</div>

5. **Plot the start-delay and response distributions.** Save this as `analysis/plot_start.py`. It draws cumulative distributions (CDFs) of start delay and response time for any set of runs, marks the deadline, and prints percentiles.

   ```python
   """CDFs of LC start delay and response time for several runs: python3 plot_start.py out.png run1.json run2.json ..."""
   import json, sys, os
   import numpy as np
   import matplotlib
   matplotlib.use("Agg")
   import matplotlib.pyplot as plt

   out, files = sys.argv[1], sys.argv[2:]
   fig, (a1, a2) = plt.subplots(1, 2, figsize=(10, 4))
   for f in files:
       d = json.load(open(f))
       rec = np.array(d["dl"]) * 1e3                 # columns: start delay, response (ms)
       if rec.size == 0:
           continue
       lab = os.path.basename(f).replace(".json", "")
       for ax, col in ((a1, 0), (a2, 1)):
           x = np.sort(rec[:, col]); y = np.arange(1, len(x) + 1) / len(x)
           ax.plot(x, y, label=lab)
       print(f"{lab:16s} start p50 {np.percentile(rec[:,0],50):6.2f}  p99 {np.percentile(rec[:,0],99):6.2f}  "
             f"max {rec[:,0].max():6.2f} | response p50 {np.percentile(rec[:,1],50):6.2f}  p99 {np.percentile(rec[:,1],99):6.2f} ms")
   a1.set_xlabel("start delay (ms)"); a2.set_xlabel("response time (ms)")
   for ax in (a1, a2):
       ax.set_ylabel("fraction of LC jobs"); ax.grid(alpha=0.3)
   a2.axvline(json.load(open(files[0]))["summary"]["deadline_ms"], color="k", ls="--", lw=1)
   a1.legend(fontsize=7); fig.tight_layout(); fig.savefig(out, dpi=150)
   print("wrote", out)
   ```

   ```bash
   cd results/w23
   python3 ../../analysis/plot_start.py start-delay.png lc-alone.json a-lc-t64.json a-lc.json a-lc-t4096.json \
       b-prio-t64.json b-prio.json b-prio-t4096.json b-prio-gemv.json
   cd ../..
   ```

   <div class="expect">One percentile line per run and a two-panel PNG. The (a) curves sit close together in the left panel; the (b) curves move right as be-tokens grows.</div>

6. **Answer the two questions.** Compute the ratios you need and write the answers, with the numbers, into `notes/w23.md`.

   ```bash
   python3 - <<'EOF'
   import json
   L = lambda f: json.load(open(f"results/w23/{f}.json"))["summary"]
   alone = L("lc-alone")
   for f in ["a-lc-t64", "a-lc", "a-lc-t4096"]:
       s = L(f); print(f"{f}: response p50 {s['p50_ms']/alone['p50_ms']:.2f}x alone, exec p50 {s['exec_p50_ms']/alone['exec_p50_ms']:.2f}x C")
   for bg in ["", "-gemv"]:
       same, prio = L("b-same" + bg), L("b-prio" + bg)
       print(f"background{bg or '-gemm'}: p99 {same['p99_ms']:.1f} -> {prio['p99_ms']:.1f} ms, "
             f"exec p50 {same['exec_p50_ms']/alone['exec_p50_ms']:.2f}x -> {prio['exec_p50_ms']/alone['exec_p50_ms']:.2f}x C")
   EOF
   ```

   <div class="expect">Three ratio lines for (a) and two before-and-after lines for (b). Copy them into notes/w23.md with one paragraph of explanation per question.</div>

## Check your result

- **Time slicing roughly doubles long jobs.** In (a), exec p50 should be between about 1.5 and 2.2 times C. Much less than 1.5 means the two contexts were not really competing (check that the BE process was running); much more than 2.2 suggests a third process or clock throttling.
- **Slice-based start delay is flat in K.** In (a), start p99 should change by at most about one slice between 64 and 4,096 rows. If it grows in proportion to K, your GPU is draining kernels rather than preempting them; record that, because it is the result the open problem "Preemption latency on consumer and workstation GPUs" asks for.
- **Priority helps, but only for compute.** b-prio must not be worse than b-same. With the GEMV, exec p50 should stay clearly above C, because priority does not reach memory bandwidth.
- **BE throughput falls under sharing.** Every BE rate in this lab should be below the matching alone rate from Lab 1.
- **Directions, not exact values.** Your numbers depend on the GPU, driver and clocks. Compare directions and ratios with the lessons, not absolute milliseconds.

## Worked solution

The complete command sequence is steps 1 to 4, then the plot and ratio scripts of steps 5 and 6. Here is how to reason from the outputs to the answers.

We did not run these GPU experiments, so the outcomes below are derived from the lessons' models, not measured. Each is stated with how to interpret the alternatives.

1. **Question 1: the time-slicing ratio.** From [Lesson 23.3](../l03-time-slicing-stream-priorities/), R ≈ u + C + (⌈C/q⌉ − 1)(q + 2δ) + δ. For C much larger than the slice q, this tends to 2C. With a few-millisecond C and a slice of a similar order, ⌈C/q⌉ is small and the ratio lands below 2. For example, with C = 3 ms, q = 2 ms and δ = 0.1 ms, R ≈ u + 3 + 2.2 + 0.1, between 5.3 and 7.3 ms, which is 1.8 to 2.4 times C depending on where in the BE slice the job arrives.
   - A ratio near 2: the slicer alternates evenly, as documented.
   - A ratio well below 2: the BE process often ran out of queued work (it synchronises every `--be-chunk` kernels), and the slicer switched early. Try `--be-chunk 32`.
   - A ratio well above 2: more than one competing context, or power-state changes. Check `nvidia-smi` during the run.
2. **The flat start delay in (a).** If start p99 stays within one slice across 64, 512 and 4,096 rows, the slicer preempts running kernels (instruction-level compute preemption). That is the signature the open problem on consumer GPUs asks you to confirm.
3. **Question 2: GEMM versus GEMV.** Priority should help more with the GEMM background. A cuBLAS GEMM of 512 rows splits into hundreds of short thread blocks. When the LC kernel arrives, the block scheduler dispatches its blocks as soon as BE blocks finish, so the wait is about one BE block, tens of microseconds, and the LC job then mostly runs on free SMs. The GEMV is limited by DRAM bandwidth, not by SMs. Priority still lets LC blocks in first, but once both run, the GEMV keeps streaming 1.9 GB per kernel and the LC job's memory traffic slows down. So s stays well above 1 even with priority, as [Lesson 23.4](../l04-mps-mig-green-contexts/) warned.
4. **The long GEMM in (b).** With 4,096 rows, each thread block runs longer and there are more of them queued, so the LC start delay grows with K. In drain-like behaviour, start delay can approach the remaining kernel time; in block-level behaviour, about one block. Which one you see tells you how your GPU's block scheduler handles priority.

A model answer for `notes/w23.md` then reads like this, with your numbers filled in: "Under time slicing the LC job took X times its alone response time, close to (or below) the 2x estimate because C is only a few slices long. Stream priority reduced p99 from A to B ms with the GEMM background but only from A' to B' ms with the GEMV background, because priority orders block dispatch but does not divide memory bandwidth."

## Common mistakes

- **The LC job starts before the BE job is running.** The CUDA context and weights take seconds to set up. Fix: keep the `sleep 5`, and check that a-be.json's run time covers the LC run.
- **Reading BE throughput from two-process runs as exact.** In (a), the BE process runs about 15 of its 75 seconds without the LC job, so its rate overstates its throughput under sharing. Fix: treat it as an upper bound, or compare one-process runs for throughput.
- **Using positive numbers for higher priority.** In PyTorch and CUDA, lower numbers are higher priority. `--prio-dl 5` makes the LC stream lower priority (or is clamped). Fix: use negative values for the LC stream.
- **Expecting stream priority to work across processes.** It does nothing between contexts. Fix: compare (b) runs with each other, not with (a).
- **Changing two things at once.** Do not change `--be-tokens` and `--be-kind` in the same comparison. Fix: one variable per pair of runs, as in the steps.
