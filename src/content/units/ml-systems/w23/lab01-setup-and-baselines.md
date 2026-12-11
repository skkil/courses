---
course: "ml-systems"
week: 23
kind: "lab"
order: 1
title: "Build the sharing harness and measure each job alone"
minutes: 18
summary: "Build the two-job harness, measure the deadline job and the best-effort kernels alone, and check the kernel times against roofline estimates, so that every later comparison has a baseline."
covers:
  - "A harness that runs a 30 Hz policy-like job and a best-effort GEMM or GEMV"
  - "The deadline job's exclusive time C and its start-delay floor"
  - "Best-effort kernel lengths from 0.4 to 11 ms, measured and estimated"
needs:
  - "Entry-tier NVIDIA GPU on Linux, with PyTorch built for CUDA (needs a GPU)"
  - "CPU-only or Apple Silicon: do step 5 only and use C = 8 ms, then go to Lab 4"
  - "Project A layout (mlsys-testbed with env/capture.sh)"
  - "About 60 minutes"
chapters:
  - { t: "0:00", title: "The task and what a good baseline looks like" }
  - { t: "2:00", title: "Preparing a quiet GPU and recording the environment" }
  - { t: "4:00", title: "Walking through share.py" }
  - { t: "9:00", title: "Measuring the deadline job alone" }
  - { t: "12:00", title: "Measuring best-effort kernels and checking the roofline" }
  - { t: "16:00", title: "Writing down C and K" }
---

## The problem

Every number this week compares sharing against running alone. Before you share anything, you need two baselines: the latency-critical (LC) job's exclusive execution time C, and the length K of each best-effort (BE) kernel. These are the inputs of the model R = s·C + B + J from [Lesson 23.2](../l02-interference-model/) and of the blocking examples in [Lesson 23.3](../l03-time-slicing-stream-priorities/).

You will build `bench/gpu_share/share.py` in Project A. The LC job is a 6-layer, 384-wide transformer encoder over 256 tokens with an action head (a stand-in for a small vision encoder plus policy head), released at 30 Hz. The BE job is either a prefill-like GEMM, whose kernel length you set with `--be-tokens`, or a decode-like GEMV that reads about 1.9 GB per iteration.

Deliverables:

- `results/w23/env.txt`, `results/w23/lc-alone.json` and four `results/w23/be-alone-*.json` files.
- A short section in `notes/w23.md` with your C (median execution time alone), the LC start-delay floor, and a table of measured versus estimated BE kernel times.

The question to answer: **how long is each BE kernel on your GPU, and how does it compare with the 33.3 ms deadline of the LC job?**

## Before you start

You need the Project A repository with its environment recorder, and a Python environment with PyTorch built for CUDA (the one you used in [Week 17](../../w17/) and [Week 18](../../w18/)).

```bash
cd mlsys-testbed
mkdir -p bench/gpu_share results/w23
python3 -c "import torch; print(torch.__version__, torch.version.cuda, torch.cuda.get_device_name())"
```

This lab needs an NVIDIA GPU on Linux. If you are CPU-only or on Apple Silicon, read the steps to understand the harness, run step 5 (it is pure arithmetic), take C = 8 ms as your exclusive time, and continue with [Lab 4](../lab04-sharing-simulator/), which reproduces the comparisons in simulation.

## Steps

1. **Quiet the GPU and record the environment.** Other processes on the GPU (a desktop compositor, a notebook kernel) add interference you did not ask for. If possible, drive the display from another GPU. Check that nothing else is running, then record the machine state.

   ```bash
   nvidia-smi --query-compute-apps=pid,process_name,used_memory --format=csv
   nvidia-smi -q -d PERFORMANCE | head -30
   bash env/capture.sh results/w23/env.txt
   ```

   <div class="expect">The first command prints only its header line (no compute processes). The performance query shows no active clock-throttle reasons at idle. results/w23/env.txt exists and names your GPU, driver and PyTorch version.</div>

2. **Create the harness.** Save the code below as `bench/gpu_share/share.py`. Three details matter. The LC loop releases a job every period and records two times per job: the start delay (until a tiny probe kernel has completed, which marks the moment the LC job reached the GPU) and the response time. The BE loop launches `--be-chunk` kernels between checks of a gate, which Lab 3 uses. Both run on separate CUDA streams whose priorities you set on the command line.

   ```python
   import argparse, json, threading, time, torch, torch.nn as nn
   p = argparse.ArgumentParser()
   p.add_argument("--role", default="deadline")              # deadline | be | both
   p.add_argument("--hz", type=float, default=30.0)
   p.add_argument("--deadline-ms", type=float, default=None)  # default: one period
   p.add_argument("--seconds", type=float, default=60.0)
   p.add_argument("--prio-dl", type=int, default=0)          # lower number = higher priority
   p.add_argument("--prio-be", type=int, default=0)
   p.add_argument("--be-kind", default="gemm")               # gemm (prefill-like) | gemv (decode-like)
   p.add_argument("--be-tokens", type=int, default=512)      # rows of the gemm: sets kernel length
   p.add_argument("--be-chunk", type=int, default=8)         # kernels launched between gate checks
   p.add_argument("--gate", default="none")                  # none | yield | slack  (role both only)
   p.add_argument("--lc-ms", type=float, default=8.0)        # LC exclusive time, measured alone
   p.add_argument("--out", default="results/w23/run.json")
   a = p.parse_args()
   dev, dt = "cuda", torch.float16
   D = (a.deadline_ms or 1000.0 / a.hz) / 1000.0
   state = {"rel": None}                                     # release time of the LC job in flight

   class PolicyLike(nn.Module):                              # vision encoder + action head stand-in
       def __init__(s, d=384, L=6, tok=256, act=56):
           super().__init__()
           s.register_buffer("x", torch.randn(1, tok, d))
           s.enc = nn.TransformerEncoder(nn.TransformerEncoderLayer(d, 6, 4 * d, batch_first=True), L)
           s.head = nn.Linear(d, act)
       def forward(s):
           return s.head(s.enc(s.x).mean(1))

   def deadline_loop(stream, rec):
       m = PolicyLike().to(dev, dt).eval(); period = 1.0 / a.hz
       torch.cuda.synchronize()                              # weights are on the GPU before we start
       with torch.inference_mode(), torch.cuda.stream(stream):
           probe = torch.zeros(1, device=dev)                # one tiny kernel marks "LC reached the GPU"
           for _ in range(10): m(); stream.synchronize()     # warm-up
           t0, k = time.perf_counter(), 0
           while time.perf_counter() - t0 < a.seconds:
               rel = t0 + k * period
               time.sleep(max(0.0, rel - time.perf_counter()))
               state["rel"] = rel
               probe.add_(1); stream.synchronize(); s = time.perf_counter()
               m(); stream.synchronize(); e = time.perf_counter()
               state["rel"] = None
               rec.append((s - rel, e - rel)); k += 1        # (start delay, response time) in seconds

   def gate_closed():
       rel = state["rel"]
       if a.gate == "none" or rel is None:
           return False
       if a.gate == "yield":
           return True
       slack = rel + D - time.perf_counter()                 # time left before the LC deadline
       return slack < 2.0 * a.lc_ms / 1000.0                # close only when slack runs short

   def be_loop(stream, rec, stop):
       with torch.inference_mode(), torch.cuda.stream(stream):
           if a.be_kind == "gemm":
               x = torch.randn(a.be_tokens, 4096, device=dev, dtype=dt)
               w = torch.randn(4096, 14336, device=dev, dtype=dt)
           else:
               x = torch.randn(1, 4096, device=dev, dtype=dt)
               w = torch.randn(4096, 4096 * 56, device=dev, dtype=dt)   # about 1.9 GB of weights
           n, t0 = 0, time.perf_counter()
           while not stop.is_set():
               while gate_closed() and not stop.is_set():
                   time.sleep(0.0002)
               for _ in range(a.be_chunk): x @ w
               stream.synchronize(); n += a.be_chunk
           rec.append(n / (time.perf_counter() - t0))

   dl_s = torch.cuda.Stream(priority=a.prio_dl); be_s = torch.cuda.Stream(priority=a.prio_be)
   rec_dl, rec_be, stop, th = [], [], threading.Event(), None
   if a.role in ("be", "both"):
       th = threading.Thread(target=be_loop, args=(be_s, rec_be, stop)); th.start()
   if a.role in ("deadline", "both"):
       deadline_loop(dl_s, rec_dl)
   else:
       time.sleep(a.seconds)
   stop.set()
   if th: th.join()
   r = sorted(e for _, e in rec_dl); n = len(r)
   st = sorted(s for s, _ in rec_dl); ex = sorted(e - s for s, e in rec_dl)
   summ = {"role": a.role, "gate": a.gate, "prio": [a.prio_dl, a.prio_be], "be_kind": a.be_kind,
           "be_tokens": a.be_tokens, "deadline_ms": D * 1e3, "n": n,
           "miss_rate": sum(e > D for e in r) / n if n else None,
           "p50_ms": 1e3 * r[n // 2] if n else None, "p99_ms": 1e3 * r[int(n * 0.99)] if n else None,
           "max_ms": 1e3 * r[-1] if n else None,
           "start_p50_ms": 1e3 * st[n // 2] if n else None, "start_p99_ms": 1e3 * st[int(n * 0.99)] if n else None,
           "exec_p50_ms": 1e3 * ex[n // 2] if n else None,
           "be_iter_per_s": rec_be[0] if rec_be else None}
   json.dump({"summary": summ, "dl": rec_dl}, open(a.out, "w")); print(json.dumps(summ))
   ```

   <div class="expect">python3 -m py_compile bench/gpu_share/share.py prints nothing. python3 bench/gpu_share/share.py --help lists the options above.</div>

3. **Measure the LC job alone.** Run it for the default 60 seconds (about 1,800 jobs). The median execution time `exec_p50_ms` is your C; `start_p50_ms` and `start_p99_ms` are the start-delay floor (host wake-up, launch and one synchronisation) that every later run includes.

   ```bash
   python3 bench/gpu_share/share.py --role deadline --out results/w23/lc-alone.json
   ```

   <div class="expect">n is about 1800, miss_rate is 0.0, start_p99_ms is well under 1 ms, and exec_p50_ms is a few milliseconds (record it: this is your C). p99_ms is only slightly above p50_ms.</div>

4. **Measure each BE kernel kind alone.** BE iterations per second tell you the kernel length: K ≈ 1,000 / iterations per second, in milliseconds. Vary the GEMM rows to cover short, medium and long kernels, and add the bandwidth-bound GEMV.

   ```bash
   S=bench/gpu_share/share.py
   python3 $S --role be --be-kind gemm --seconds 30 --out results/w23/be-alone-gemm.json
   python3 $S --role be --be-kind gemm --be-tokens 64 --seconds 30 --out results/w23/be-alone-gemm-t64.json
   python3 $S --role be --be-kind gemm --be-tokens 4096 --seconds 30 --out results/w23/be-alone-gemm-t4096.json
   python3 $S --role be --be-kind gemv --seconds 30 --out results/w23/be-alone-gemv.json
   ```

   <div class="expect">Each run prints a summary with n equal to 0 (no LC jobs) and a be_iter_per_s value. The rate falls as be-tokens grows, roughly in proportion once the GEMM is compute-bound (512 to 4096 rows), and much less between 64 and 512 rows.</div>

5. **Estimate the same kernels with the roofline (any machine).** Save this as `analysis/kernel_estimates.py` and run it. It uses the Entry-tier numbers from the [Hardware tab](../../hardware/); edit them for your GPU.

   ```python
   """Roofline estimates of the BE kernels in share.py (edit the tier numbers for your GPU)."""
   FLOPS = 45e12   # Entry tier, effective FP16 FLOP/s (estimate)
   BW = 272e9      # Entry tier, DRAM bytes/s
   B = 2           # bytes per FP16 element

   def gemm(m, k=4096, n=14336):
       flops = 2 * m * k * n
       bytes_ = B * (k * n + m * k + m * n)          # weight + input + output, each once
       t = max(flops / FLOPS, bytes_ / BW)
       bound = "compute" if flops / FLOPS > bytes_ / BW else "memory"
       return flops, bytes_, t, bound

   print(f"ridge point: {FLOPS / BW:.0f} FLOP/byte")
   for m in (64, 512, 4096):
       f, by, t, bound = gemm(m)
       print(f"gemm {m:5d} rows: {f/1e9:7.1f} GFLOP, {by/1e6:6.1f} MB, "
             f"intensity {f/by:6.0f} FLOP/B, {t*1e3:6.2f} ms ({bound}-bound), {1/t:7.0f} kernels/s")
   w = B * 4096 * 4096 * 56
   print(f"gemv: {w/1e9:.2f} GB of weights, {w/BW*1e3:.2f} ms per kernel (memory-bound), {BW/w:.0f} kernels/s")
   ```

   ```bash
   python3 analysis/kernel_estimates.py
   ```

   <div class="expect">Four lines after the ridge point: the 64-row GEMM is memory-bound at about 0.44 ms, the 512-row GEMM compute-bound at about 1.3 ms, the 4096-row GEMM about 10.7 ms, and the GEMV about 6.9 ms.</div>

6. **Write the baseline into your notes.** In `notes/w23.md`, record C, the start-delay floor, and a four-row table of measured K (from step 4) next to estimated K (from step 5), with the ratio. Keep C: you pass it as `--lc-ms` in Lab 3 and as `--C` in Lab 4.

   ```bash
   python3 - <<'EOF'
   import json
   for f in ["lc-alone", "be-alone-gemm-t64", "be-alone-gemm", "be-alone-gemm-t4096", "be-alone-gemv"]:
       s = json.load(open(f"results/w23/{f}.json"))["summary"]
       if s["n"]:
           print(f"{f}: C = {s['exec_p50_ms']:.2f} ms, start p50/p99 = {s['start_p50_ms']:.3f}/{s['start_p99_ms']:.3f} ms")
       else:
           print(f"{f}: K = {1000 / s['be_iter_per_s']:.2f} ms per kernel")
   EOF
   ```

   <div class="expect">Five lines: one C with its start-delay floor, and four K values. Paste them into notes/w23.md.</div>

## Check your result

- **C fits the deadline with room to spare.** C should be well under 33.3 ms. If it is above about 15 ms, time slicing will miss deadlines in Lab 2 for the reason derived in Lesson 23.3; note this before you go on.
- **Measured K is at least the estimate.** Real kernels rarely beat the roofline. A measured K below the estimate means your tier numbers are too low for your GPU (or the kernel was not running).
- **The compute-bound GEMMs scale with rows.** K for 4,096 rows should be about 8 times K for 512 rows. The 64-row GEMM should be far less than 8 times faster than the 512-row one, because it is memory-bound.
- **The GEMV matches bandwidth.** 1.88 GB divided by your measured K should be a large fraction (typically 70 to 90%) of your GPU's DRAM bandwidth.
- **The start-delay floor is small.** start_p99_ms alone should be a fraction of a millisecond; later runs are compared against it.

## Worked solution

The finished harness is the code in step 2, and the commands below are the complete measurement sequence.

```bash
cd mlsys-testbed && mkdir -p results/w23 && bash env/capture.sh results/w23/env.txt
S=bench/gpu_share/share.py
python3 $S --role deadline --out results/w23/lc-alone.json
python3 $S --role be --be-kind gemm --seconds 30 --out results/w23/be-alone-gemm.json
python3 $S --role be --be-kind gemm --be-tokens 64 --seconds 30 --out results/w23/be-alone-gemm-t64.json
python3 $S --role be --be-kind gemm --be-tokens 4096 --seconds 30 --out results/w23/be-alone-gemm-t4096.json
python3 $S --role be --be-kind gemv --seconds 30 --out results/w23/be-alone-gemv.json
python3 analysis/kernel_estimates.py
```

How the key parts work:

1. **Release times are fixed in advance.** Job k is released at t0 + k × period, not "one period after the previous job finished". A late job therefore does not shift later releases, and lateness shows up as response time, which is what a real control loop experiences.
2. **The probe separates waiting from running.** CUDA launches are asynchronous, so the host clock alone cannot tell when the LC job got the GPU. The one-element `add_` followed by a synchronisation completes only when the LC stream actually ran on the GPU. Start delay therefore estimates B + J, and response minus start delay estimates s·C.
3. **The BE loop synchronises every chunk.** This keeps at most `--be-chunk` kernels queued, so a gate (Lab 3) can take effect within one chunk. It also makes the iteration count an honest throughput measure.

The roofline output, computed here with the Entry-tier numbers above (it is arithmetic, not a measurement):

```text
ridge point: 165 FLOP/byte
gemm    64 rows:     7.5 GFLOP,  119.8 MB, intensity     63 FLOP/B,   0.44 ms (memory-bound),    2270 kernels/s
gemm   512 rows:    60.1 GFLOP,  136.3 MB, intensity    441 FLOP/B,   1.34 ms (compute-bound),     748 kernels/s
gemm  4096 rows:   481.0 GFLOP,  268.4 MB, intensity   1792 FLOP/B,  10.69 ms (compute-bound),      94 kernels/s
gemv: 1.88 GB of weights, 6.91 ms per kernel (memory-bound), 145 kernels/s
```

How to read your own measurements against it. We did not run the GPU part, so what follows is derived from the lessons, not measured. Expect measured K to be 1.1 to 2 times the estimates: the 45 TFLOPS figure is already an effective estimate, but tile quantisation and clock behaviour add more. The GEMV should land closest to its estimate, because streaming 1.9 GB is easy to do near peak bandwidth.

The answer to the deliverable question follows from these numbers. On the Entry tier, BE kernels range from about 0.4 ms (64 rows) to about 11 ms (4,096 rows). The short ones are small against a 33.3 ms deadline; the long GEMM and the GEMV are a third and a fifth of it. Under drain semantics those long kernels become the blocking term B ([Lesson 23.3](../l03-time-slicing-stream-priorities/)), which is exactly what Lab 2 measures.

## Common mistakes

- **Measuring with something else on the GPU.** A browser or notebook using the same GPU adds time slicing you did not intend. Fix: check `nvidia-smi --query-compute-apps` before every run and record it.
- **Skipping warm-up.** The first iterations include cuBLAS heuristics, memory allocation and clock ramp-up. Fix: the harness warms up the LC model; for BE, ignore runs shorter than about 10 seconds.
- **Reading response time as execution time.** Response includes the start delay. Fix: use `exec_p50_ms` for C, not `p50_ms`.
- **Mixing units.** `be_iter_per_s` is kernels per second; K in milliseconds is 1,000 divided by it.
- **Running out of memory with the GEMV.** Its weight is about 1.9 GB; together with a desktop session and the LC model this still fits in 8 GB, but not alongside another large process. Fix: close other GPU programs, or reduce the factor 56 and note the new size.
