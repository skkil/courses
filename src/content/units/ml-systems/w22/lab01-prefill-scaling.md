---
course: "ml-systems"
week: 22
kind: "lab"
order: 1
title: "Measure and fit prefill cost against context length"
minutes: 20
summary: "Measure prefill time from 512 to 16K tokens with llama-bench, fit it to a + b·n + c·n², and compare the measured crossover with the cost model."
covers:
  - "Setting up the Week 22 bench folder and environment record"
  - "A prefill sweep with llama-bench, saved as JSON lines"
  - "A least-squares fit of the quadratic cost model, tested first on synthetic data"
  - "Explaining why the measured crossover differs from P/(L·h·d_h)"
needs:
  - "Entry tier or better; CPU path: a CPU build of llama.cpp with contexts up to 8K; Apple Silicon: the Metal build"
  - "Project A layout with llama.cpp built in third_party/ (Week 2) and env/capture.sh"
  - "Python 3.10+ with numpy (CPU only for the analysis)"
  - "About 1 hour"
chapters:
  - { t: "0:00", title: "The task and what a good answer looks like" }
  - { t: "2:00", title: "Environment record, model download, checking flags" }
  - { t: "5:00", title: "The prefill sweep" }
  - { t: "8:00", title: "Testing the fit on synthetic data with known answers" }
  - { t: "12:00", title: "Fitting your measurements" }
  - { t: "15:00", title: "Worked solution: reading the coefficients" }
---

## The problem

[Lesson 22.2](../l02-the-long-context-cost-model/) predicted that prefill cost has a linear part (the weight matrices) and a quadratic part (attention), with a crossover at n&#42; = P/(L·h·d<sub>h</sub>). In this lab problem you measure prefill time on your own tier and check that prediction.

You use Qwen2.5-1.5B-Instruct as a GGUF file in Q8_0. Its native context is 32K tokens and its 16-bit KV is 28 KiB per token, so every tier fits it. Its shape: 28 layers, 12 query heads, 2 KV heads, head dimension 128, about 1.31B non-embedding parameters.

Deliverables, all in the Project A repo <code>mlsys-testbed/</code>:

- <code>results/w22/env.txt</code> (environment record) and <code>results/w22/prefill.jsonl</code> (the sweep);
- <code>analysis/w22_fit.py</code> (the fit script, reused in Lab 22.2);
- in <code>notes/w22.md</code>: the fitted prefill curve with its coefficients, and one paragraph answering the question below.

The question: **what is your measured crossover length b/c, how does it compare with the model's P/(L·h·d<sub>h</sub>), and why do they differ?**

## Before you start

You need the Project A layout from earlier weeks: llama.cpp built under <code>third_party/llama.cpp</code> and pinned to a commit ([Week 2](../../w02/)), and the environment capture script <code>env/capture.sh</code>. Create this week's folders:

```bash
cd mlsys-testbed
mkdir -p bench/longctx results/w22 analysis notes models
```

Download the model from the official GGUF repository (1.89 GB). Recent versions of the Hugging Face command-line tool are called <code>hf</code>; older ones use <code>huggingface-cli download</code> with the same arguments.

```bash
hf download Qwen/Qwen2.5-1.5B-Instruct-GGUF qwen2.5-1.5b-instruct-q8_0.gguf --local-dir models
```

## Steps

1. Record the machine state. Every number this week must be traceable to a machine, a build and a driver.

   ```bash
   bash env/capture.sh results/w22/env.txt
   ```

   <div class="expect">results/w22/env.txt exists and names your GPU or CPU, driver, OS and the llama.cpp commit.</div>

2. Check the flags of your pinned llama-bench build. This lab and the next need <code>-d</code> (context depth), <code>-ctk</code>/<code>-ctv</code> (KV cache types) and <code>-fa</code> (flash attention), and JSON-lines output.

   ```bash
   B=third_party/llama.cpp/build/bin
   $B/llama-bench --help | grep -E "n-depth|flash-attn|cache-type|output"
   ```

   <div class="expect">Lines for -d, --n-depth; -fa, --flash-attn (current builds take on, off or auto; older builds take 0 or 1); -ctk and -ctv; and -o with jsonl among the formats.</div>

3. Run the prefill sweep. <code>-p</code> lists prompt lengths, <code>-n 0</code> means no generation, <code>-r 3</code> repeats each test three times. llama-bench sizes the context to fit each test.

   ```bash
   B=third_party/llama.cpp/build/bin; M=models/qwen2.5-1.5b-instruct-q8_0.gguf
   $B/llama-bench -m $M -p 512,2048,4096,8192,16384 -n 0 -r 3 -o jsonl > results/w22/prefill.jsonl
   ```

   On the CPU path, stop at 8K, because each repetition of a long prompt takes minutes:

   ```bash
   $B/llama-bench -m $M -p 512,1024,2048,4096,8192 -n 0 -r 3 -o jsonl > results/w22/prefill.jsonl
   ```

   <div class="expect">Five lines of JSON, one per prompt length, each with n_prompt, n_gen = 0, avg_ns and avg_ts (tokens per second). Tokens per second should fall as n_prompt grows.</div>

4. Write the fit script. It reads the sweep, fits t(n) = a + b·n + c·n² by least squares, and prints the crossover b/c, the length at which the quadratic term costs as much time as the linear one. It also fits decode files for Lab 22.2 if they exist.

   ```python
   """Fit llama-bench sweeps to the long-context cost model (Week 22, Labs 1 and 2)."""
   import json, sys
   import numpy as np

   def load(path):
       with open(path) as f:
           return [json.loads(line) for line in f if line.strip()]

   def fit_prefill(rows):
       # prefill tests: n_prompt > 0, n_gen == 0; avg_ns is the time for the whole prompt
       pts = sorted((r["n_prompt"], r["avg_ns"] / 1e9) for r in rows if r["n_prompt"] > 0 and r["n_gen"] == 0)
       n = np.array([p[0] for p in pts], float); t = np.array([p[1] for p in pts])
       A = np.stack([np.ones_like(n), n, n**2], axis=1)
       (a, b, c), *_ = np.linalg.lstsq(A, t, rcond=None)
       print("prefill: n, time (s), tokens/s, fit (s)")
       for ni, ti in zip(n, t):
           print(f"  {int(ni):6d}  {ti:8.3f}  {ni/ti:9.0f}  {a + b*ni + c*ni**2:8.3f}")
       print(f"  t(n) = {a:.3g} + {b:.3g}*n + {c:.3g}*n^2")
       if c > 0:
           print(f"  measured crossover b/c = {b/c:,.0f} tokens (attention time = linear time)")
       else:
           print("  c <= 0: no quadratic term visible; extend the sweep or add repetitions")
       return a, b, c

   def fit_decode(rows, label):
       # decode tests: n_gen > 0; step time = avg_ns / n_gen; context = depth + half the generated tokens
       pts = sorted((r["n_depth"] + r["n_gen"] / 2, r["avg_ns"] / 1e9 / r["n_gen"]) for r in rows if r["n_gen"] > 0)
       n = np.array([p[0] for p in pts]); t = np.array([p[1] for p in pts])
       A = np.stack([np.ones_like(n), n], axis=1)
       (d, e), *_ = np.linalg.lstsq(A, t, rcond=None)
       print(f"decode ({label}): context, step (ms), fit (ms)")
       for ni, ti in zip(n, t):
           print(f"  {int(ni):6d}  {ti*1e3:7.2f}  {(d + e*ni)*1e3:7.2f}")
       print(f"  step(n) = {d*1e3:.3f} ms + {e*1e6:.4f} us*n ; doubling point d/e = {d/e:,.0f} tokens")
       return d, e

   if __name__ == "__main__":
       res = sys.argv[1] if len(sys.argv) > 1 else "results/w22"
       fit_prefill(load(f"{res}/prefill.jsonl"))
       for name, label in [("decode.jsonl", "16-bit KV"), ("decode-q8.jsonl", "8-bit KV")]:
           try:
               fit_decode(load(f"{res}/{name}"), label)
           except FileNotFoundError:
               print(f"(no {name} yet)")
       # the model's prediction for Qwen2.5-1.5B: linear 2*P_nonemb per token, attention 2*L*(h*dh) per token pair
       P, L, hd = 1.31e9, 28, 12 * 128
       print(f"model crossover P/(L*h*dh) = {P/(L*hd):,.0f} tokens")
   ```

   Save it as <code>analysis/w22_fit.py</code>.

   <div class="expect">The file exists; nothing runs yet.</div>

5. Test the fit on data with known answers before you trust it on yours. This generator writes llama-bench-like records from the cost model with assumed rates (20 TFLOPS for the linear part, 10 TFLOPS for attention, 70% of 272 GB/s for decode) plus 2% noise. The true crossover of this synthetic data is 2·P/20 TFLOPS divided by 2·L·h·d<sub>h</sub>/10 TFLOPS, about 15,200 tokens. Save it as <code>bench/longctx/make_synth.py</code>.

   ```python
   # synthetic llama-bench-like records from the cost model, ONLY to test the fit script
   import json, random, sys
   out = sys.argv[1]; rng = random.Random(1)
   P, L, hd = 1.31e9, 28, 1536
   lin_rate, att_rate = 20e12, 10e12          # assumed FLOP/s, not measured
   W, kv, BW = 1.64e9, 28672, 272e9 * 0.7     # assumed: 70% of 272 GB/s
   def noise(x): return x * (1 + rng.gauss(0, 0.02))
   with open(f"{out}/prefill.jsonl", "w") as f:
       for n in [512, 2048, 4096, 8192, 16384]:
           t = 2*P*n/lin_rate + 2*L*hd*n*n/att_rate
           f.write(json.dumps({"n_prompt": n, "n_gen": 0, "n_depth": 0, "avg_ns": int(noise(t)*1e9)}) + "\n")
   for name, kvb in [("decode.jsonl", kv), ("decode-q8.jsonl", kv*8.5/16)]:
       with open(f"{out}/{name}", "w") as f:
           for d in [0, 2048, 8192, 16384]:
               step = (W + (d + 32)*kvb) / BW
               f.write(json.dumps({"n_prompt": 0, "n_gen": 64, "n_depth": d, "avg_ns": int(noise(step*64)*1e9)}) + "\n")
   ```

   ```bash
   mkdir -p results/w22/synthetic
   python3 bench/longctx/make_synth.py results/w22/synthetic
   python3 analysis/w22_fit.py results/w22/synthetic
   ```

   <div class="expect">A fitted crossover close to 15,000 tokens (the worked solution shows 15,817). If the fit cannot recover a known answer from clean synthetic data, it will not recover one from yours.</div>

6. Fit your own measurements and copy the output into <code>notes/w22.md</code>.

   ```bash
   python3 analysis/w22_fit.py results/w22
   ```

   <div class="expect">A table of n, time, tokens/s and fitted time, the fitted curve, your measured crossover, and the model crossover of 30,459 tokens. Decode lines say "(no decode.jsonl yet)" until Lab 22.2.</div>

## Check your result

- **Tokens per second must fall with n.** If pp16384 runs as fast per token as pp512, the quadratic term is invisible: check that the long tests really ran (n_prompt in the file) and that flash attention is not silently disabled with a different kernel.
- **c must be positive.** A negative c means noise dominates; add repetitions (<code>-r 5</code>) or longer prompts.
- **The fitted curve must pass within a few percent of every point.** A two-term model with an intercept fits a clean sweep almost exactly.
- **The order of magnitude must match the cost model.** At 16K the model predicts 6.6×10<sup>13</sup> FLOPs. Divide by your measured time: the delivered rate must be below your tier's peak (about 45 TFLOPS for Entry, far less for a CPU). If it is above, the timing is wrong.
- **Your measured crossover b/c should be at or below 30,459 tokens.** The reason is in the worked solution.

## Worked solution

**1. What the synthetic test shows.** Input: the synthetic records written by <code>make_synth.py</code> above (seed 1, assumed rates; this is not a measurement of any machine). Output of <code>python3 analysis/w22_fit.py results/w22/synthetic</code>, prefill part:

```text
prefill: n, time (s), tokens/s, fit (s)
     512     0.071       7200     0.076
    2048     0.313       6539     0.308
    4096     0.682       6008     0.679
    8192     1.625       5041     1.629
   16384     4.358       3760     4.357
  t(n) = 0.00667 + 0.00013*n + 8.25e-09*n^2
  measured crossover b/c = 15,817 tokens (attention time = linear time)
model crossover P/(L*h*dh) = 30,459 tokens
```

The true coefficients are b = 2 × 1.31×10<sup>9</sup> / 2×10<sup>13</sup> = 1.31×10<sup>−4</sup> s per token and c = 2 × 28 × 1,536 / 10<sup>13</sup> = 8.6×10<sup>−9</sup> s per token². The fit recovers b and c within about 4%, and the crossover within about 4% of the true 15,200. The intercept a should be zero; the 7 ms it reports is noise. The script works.

**2. How the key parts work.**

1. <code>fit_prefill</code> keeps only prefill records (<code>n_gen == 0</code>) and converts <code>avg_ns</code>, the mean time of one whole prompt, to seconds.
2. It builds a design matrix with columns 1, n and n² and solves the least-squares problem with <code>np.linalg.lstsq</code>. This is ordinary linear regression; the model is linear in a, b and c even though it is quadratic in n.
3. The crossover b/c is where c·n² = b·n, the length at which attention time equals linear-layer time.
4. The model crossover uses the non-embedding parameter count (1.31B), because prefill computes logits only for the last token and the input embedding is a lookup ([Lesson 22.2](../l02-the-long-context-cost-model/)).

**3. Reading your own output (derived, not measured).** On the Entry tier at an assumed 50% of 45 TFLOPS, the cost model predicts about 0.06 s for 512 tokens and about 2.9 s for 16,384 tokens; on a CPU expect tens of times longer. At 16K the model puts 35% of FLOPs in attention, so tokens per second should be visibly lower at 16K than at 2K.

**4. The answer to the question.** The model crossover counts FLOPs: 2·P·n against 2·L·(h·d<sub>h</sub>)·n², giving 30,459 tokens. The measured crossover compares **times**, so it is the FLOP crossover scaled by the ratio of the two efficiencies:

<div class="formula">b/c (measured) = n&#42; × (attention FLOP/s) / (linear FLOP/s)</div>

Attention kernels usually run at a lower fraction of peak than the large matrix multiplications of the linear layers: they do softmax and masking work that is not matrix math, they have small head dimensions, and decode-style tiling is less efficient. So the measured crossover is typically **below** 30K, often by a factor of 1.5 to 3. A crossover above 30K would mean attention runs more efficiently than the GEMMs, which is worth investigating (for example, a weak GEMM path for Q8_0 weights). On the CPU path, where the sweep ends at 8K, the fit is less certain: the quadratic term is only about 20% of the FLOPs at 8K, so report the crossover with that caveat.

## Common mistakes

- **Mixing prefill and decode records.** Running <code>-p</code> and <code>-n</code> together writes both kinds of tests into one file. Use <code>-n 0</code> here, and filter on <code>n_gen == 0</code> as the script does.
- **Reading avg_ts as time.** <code>avg_ts</code> is tokens per second, <code>avg_ns</code> is nanoseconds per test. Time per prompt is <code>avg_ns / 1e9</code>, or <code>n_prompt / avg_ts</code>.
- **No environment record.** A curve without the build, driver and power state behind it cannot be compared with anything. Run <code>env/capture.sh</code> before the sweep, every time.
- **Changing two variables at once.** Keep the model file, thread count and flash-attention setting fixed across the sweep; only the prompt length changes.
- **Using the total parameter count in the model crossover.** The 1.54B total includes a 233M-parameter embedding table that costs no FLOPs per prompt token; use 1.31B.
