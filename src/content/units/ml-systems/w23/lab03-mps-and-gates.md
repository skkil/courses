---
course: "ml-systems"
week: 23
kind: "lab"
order: 3
title: "Try MPS, then gate best-effort submission"
minutes: 24
summary: "Run the deadline job and best-effort work as MPS clients with a priority and an SM cap, then in one process behind a yield gate and a slack-aware gate, and measure what each costs in misses and in best-effort throughput."
covers:
  - "Starting and stopping an MPS daemon in a single-user setup"
  - "MPS client priority and the active-thread percentage cap"
  - "Yield and slack-aware gates at deadlines of 16, 33 and 66 ms"
needs:
  - "Entry-tier NVIDIA GPU on Linux (needs a GPU; MPS needs Linux); CPU-only: use the corun, yield and slack policies in Lab 4"
  - "Lab 1's share.py and your measured C"
  - "About 90 minutes"
chapters:
  - { t: "0:00", title: "Spatial sharing and feed control: what we expect" }
  - { t: "2:30", title: "Starting MPS and checking the clients" }
  - { t: "7:00", title: "MPS with priority, then with a 50% cap" }
  - { t: "11:00", title: "The yield gate and its blocking term" }
  - { t: "15:30", title: "The slack-aware gate at three deadlines" }
  - { t: "20:00", title: "Answering the question" }
---

## The problem

[Lesson 23.4](../l04-mps-mig-green-contexts/) described MPS as "runs together but not fairly": kernels from several processes share the SMs, with hint priorities, a static SM cap, and no preemption. [Lesson 23.6](../l06-preemption-from-outside/) described feed control: get priority from outside the GPU by not submitting best-effort (BE) work while the latency-critical (LC) job needs it. This lab measures both on your GPU.

You run two experiments:

- **(c) MPS:** the BE job as an MPS client with `CUDA_MPS_CLIENT_PRIORITY=1`, then also capped with `CUDA_MPS_ACTIVE_THREAD_PERCENTAGE=50`.
- **(d) Gates:** one process with `--gate yield` (BE waits while any LC job is in flight) and `--gate slack` (BE waits only when the LC job's remaining slack drops below 2C), at deadlines of 16, 33 and 66 ms.

Deliverables: JSON files under `results/w23/` (or a documented MPS failure), and in `notes/w23.md` the answer to:

**How much BE throughput did the slack gate keep relative to the yield gate at the 66 ms deadline, and what did each gate cost in LC misses at 16 ms?**

## Before you start

You need Lab 1's harness and your C (the `exec_p50_ms` of `lc-alone.json`). Set it once as a shell variable; the commands below use it.

```bash
cd mlsys-testbed
C=$(python3 -c "import json; print(round(json.load(open('results/w23/lc-alone.json'))['summary']['exec_p50_ms'], 2))")
echo "C = $C ms"
S=bench/gpu_share/share.py
bash env/capture.sh results/w23/env-lab3.txt
```

MPS runs on Linux only. Whether your GPU and driver accept it varies; if they do not, keep the log and record "MPS unavailable on this GPU and driver" as a result. That is a valid outcome. CPU-only students: the `corun`, `yield` and `slack` policies of [Lab 4](../lab04-sharing-simulator/) model these configurations.

## Steps

1. **Start an MPS daemon for your user.** This follows the single-user setup in the NVIDIA MPS quick start: choose a GPU, point the pipe and log directories at your home directory, and start the control daemon.

   ```bash
   export CUDA_VISIBLE_DEVICES=0
   export CUDA_MPS_PIPE_DIRECTORY=$HOME/.mps/pipe CUDA_MPS_LOG_DIRECTORY=$HOME/.mps/log
   mkdir -p $CUDA_MPS_PIPE_DIRECTORY $CUDA_MPS_LOG_DIRECTORY
   nvidia-cuda-mps-control -d
   ls $CUDA_MPS_PIPE_DIRECTORY; cat $CUDA_MPS_LOG_DIRECTORY/control.log
   ```

   <div class="expect">The daemon starts silently. The pipe directory contains control files, and control.log shows the daemon starting. If the command fails or the log reports an error, save the log to results/w23/mps-failure.log and skip to step 4.</div>

2. **Run (c) with BE at lower client priority.** CUDA programs started in this shell connect to MPS automatically. The BE client gets priority 1 (below normal); the documentation calls priorities hints, not guarantees.

   ```bash
   CUDA_MPS_CLIENT_PRIORITY=1 python3 $S --role be --be-kind gemm --seconds 75 --out results/w23/c-be.json &
   sleep 5; nvidia-smi    # look for nvidia-cuda-mps-server among the compute processes
   python3 $S --role deadline --out results/w23/c-lc.json; wait
   ```

   <div class="expect">nvidia-smi shows the MPS server process (on recent drivers the clients are listed too). c-lc.json's start_p99_ms is low, close to the alone floor, because there is no time slice to wait for; exec_p50_ms is above C because the two jobs share SMs and bandwidth. If the first client hangs or errors, check server.log in the log directory.</div>

3. **Repeat (c) with the BE client capped at half the SMs, then stop MPS.** The cap limits threads (effectively SMs) for the BE client; it does not limit memory bandwidth.

   ```bash
   CUDA_MPS_CLIENT_PRIORITY=1 CUDA_MPS_ACTIVE_THREAD_PERCENTAGE=50 \
     python3 $S --role be --be-kind gemm --seconds 75 --out results/w23/c50-be.json &
   sleep 5; python3 $S --role deadline --out results/w23/c50-lc.json; wait
   echo quit | nvidia-cuda-mps-control
   cp $CUDA_MPS_LOG_DIRECTORY/server.log results/w23/mps-server.log 2>/dev/null || true
   unset CUDA_MPS_PIPE_DIRECTORY CUDA_MPS_LOG_DIRECTORY
   ```

   <div class="expect">The LC exec_p50_ms is lower than in step 2 (more SMs left for it), and c50-be.json's BE rate is lower than c-be.json's. After quit, nvidia-smi no longer lists the MPS server.</div>

4. **Run (d) with the yield gate at three deadlines.** One process again, MPS stopped. The gate is checked every `--be-chunk` kernels (8 by default), so up to 8 BE kernels may already be queued when an LC job is released. That queue is the blocking term B of this gate.

   ```bash
   for D in 16 33 66; do
     python3 $S --role both --gate yield --lc-ms $C --deadline-ms $D --out results/w23/d-yield-$D.json
   done
   python3 $S --role both --gate yield --lc-ms $C --deadline-ms 33 --be-chunk 1 --out results/w23/d-yield-33-chunk1.json
   ```

   <div class="expect">The BE rate is the same for all three deadlines (the yield gate ignores the deadline), and the miss rate falls as D grows. With --be-chunk 1, p99_ms drops (less queued BE work to wait for) and the BE rate drops too (one synchronisation per kernel).</div>

5. **Run (d) with the slack gate at the same deadlines.** The slack gate lets BE work continue while the LC job runs, closing only when less than 2C remains before the LC deadline.

   ```bash
   for D in 16 33 66; do
     python3 $S --role both --gate slack --lc-ms $C --deadline-ms $D --out results/w23/d-slack-$D.json
   done
   ```

   <div class="expect">The BE rate is higher than the yield gate's at every deadline. At 66 ms the miss rate stays near zero; at 16 ms it may be higher than yield's, because the gate closes late and up to a chunk of BE kernels is still queued.</div>

6. **Tabulate and answer.** Print the miss rate and BE rate of every (c) and (d) run, compute the slack-to-yield BE ratio at each deadline, and write the answer into `notes/w23.md`.

   ```bash
   python3 - <<'EOF'
   import json, os
   L = lambda f: json.load(open(f"results/w23/{f}.json"))["summary"]
   base = L("be-alone-gemm")["be_iter_per_s"]
   for f in ["c-lc", "c50-lc"]:
       if os.path.exists(f"results/w23/{f}.json"):
           s, b = L(f), L(f.replace("lc", "be"))
           print(f"{f}: miss {s['miss_rate']:.3f}, p99 {s['p99_ms']:.1f} ms, BE {b['be_iter_per_s']/base:.2f} of alone (upper bound)")
   for D in (16, 33, 66):
       y, s = L(f"d-yield-{D}"), L(f"d-slack-{D}")
       print(f"D={D}: yield miss {y['miss_rate']:.3f} BE {y['be_iter_per_s']/base:.2f} | "
             f"slack miss {s['miss_rate']:.3f} BE {s['be_iter_per_s']/base:.2f} | slack/yield BE {s['be_iter_per_s']/y['be_iter_per_s']:.2f}")
   EOF
   ```

   <div class="expect">Up to two MPS lines and three deadline lines. The slack/yield ratio is above 1 at every deadline. Copy the lines into notes/w23.md with your answer.</div>

## Check your result

- **MPS removes the slice wait.** If MPS ran, c-lc's start_p99_ms should be close to the alone floor and well below a-lc's from Lab 2, while its exec_p50_ms is above C.
- **The cap protects compute, not bandwidth.** c50-lc should run faster than c-lc, but not as fast as alone, because the BE client still shares DRAM bandwidth.
- **Yield's BE rate is independent of D.** If it varies by more than a few percent across deadlines, something else changed between runs.
- **Misses fall as D grows, for both gates.** A gate that misses more at 66 ms than at 33 ms points to a measurement problem (a background process, clock throttling).
- **Slack keeps more BE throughput than yield.** If not, check that you passed `--lc-ms` with your real C: a large `--lc-ms` makes the slack gate close almost immediately.

## Worked solution

The complete sequence is steps 1 to 6. We did not run these GPU experiments; the expectations below are derived from the lessons and from the simulator in [Lab 4](../lab04-sharing-simulator/), not measured.

1. **MPS (c).** In the model R = s·C + B + J, MPS sets B near zero (no time slice, no context switch) and raises s. Expect start delay near the alone floor and exec time between C and about 2C, depending on how much bandwidth the GEMM takes. The 50% cap lowers s for the LC job and cuts BE throughput. If the LC job still misses under MPS, it is bandwidth, which no MPS setting partitions.
2. **Why the yield gate is not instantaneous.** The gate stops new chunks, but up to `--be-chunk` kernels are already queued, all on a stream of equal priority. With 512-row GEMMs of about 1.3 ms on the Entry tier, that is up to 8 × 1.3 ≈ 10.7 ms of blocking. So R can reach about C + 10.7 ms. At a 16 ms deadline with C around 3 to 8 ms, that explains occasional misses even with yield. With `--be-chunk 1`, B falls to one kernel (about 1.3 ms), at the cost of a synchronisation per kernel.
3. **Why the slack gate keeps more throughput.** It lets BE kernels co-run with the LC job and closes only when the remaining slack drops below 2C. At 66 ms the slack rarely gets that low, so BE work almost never stops: its throughput approaches the co-run rate, and misses stay near zero because 66 ms is far above s·C + B. In the simulator with C = 8 ms and a fixed 66 ms tolerance, the slack policy co-runs on every job and reaches a BE share of 0.825 against 0.757 for yield, a ratio of about 1.09. Your measured ratio depends on how much the co-running GEMM slows down while the LC job runs.
4. **The 16 ms deadline is where the gates differ in misses.** The slack gate closes at 16 − 2C ms after release; if C is 3 ms, that is 10 ms after release, by which time the LC job has usually finished, so the gate behaves like no gate. Then misses come from co-run slowdown plus queued BE work. Yield gives up throughput to protect that tight deadline.

A model answer: "At D = 66 ms the slack gate kept X times the BE throughput of the yield gate (simulator: about 1.09) with no measurable increase in misses. At D = 16 ms the yield gate missed Y% and the slack gate Z%; the difference comes from the up to eight queued BE kernels, which neither gate can recall. A finer --be-chunk or a priority stream for the LC job would shrink that blocking term."

## Common mistakes

- **Leaving MPS running.** Every CUDA program in that shell (and others using the same pipe directory) then goes through MPS, including the (d) runs. Fix: `echo quit | nvidia-cuda-mps-control` and unset the two variables, as in step 3.
- **Mismatched MPS environment.** A client that does not see the same `CUDA_MPS_PIPE_DIRECTORY` as the daemon runs without MPS. Fix: export the variables in the same shell before starting both the daemon and the clients.
- **A wrong `--lc-ms`.** The slack gate's threshold is 2 × `--lc-ms`. Passing the default 8 ms when your C is 3 ms makes the gate close too early. Fix: use the measured C as in Before you start.
- **Forgetting the queued chunk.** Expecting the yield gate to give zero blocking. Fix: account for `--be-chunk` × K in your explanation, and test with `--be-chunk 1`.
- **Treating an MPS failure as a lab failure.** "MPS unavailable on this GPU and driver" with the log attached is a result. Fix: record it in notes/w23.md and continue with (d).
