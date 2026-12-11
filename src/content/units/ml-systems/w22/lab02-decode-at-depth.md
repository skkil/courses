---
course: "ml-systems"
week: 22
kind: "lab"
order: 2
title: "Decode step time at depth, 16-bit versus 8-bit KV"
minutes: 18
summary: "Measure how the decode step grows with the context already in the cache, with 16-bit and 8-bit KV, and find the context length at which the step time doubles."
covers:
  - "Decode sweeps at context depth with llama-bench -d"
  - "Repeating the sweep with a q8_0 KV cache, changing one variable"
  - "Fitting step(n) = d + e·n and computing the doubling point d/e"
needs:
  - "Lab 22.1 completed: the model file, results/w22/env.txt and analysis/w22_fit.py"
  - "Entry tier or better; CPU path: the CPU build with depths up to 8K; Apple Silicon: the Metal build"
  - "About 45 minutes"
chapters:
  - { t: "0:00", title: "The question: when does KV reading double the step?" }
  - { t: "1:30", title: "Predicting the answer from bytes" }
  - { t: "4:00", title: "The 16-bit and 8-bit sweeps" }
  - { t: "8:00", title: "Fitting and the doubling point" }
  - { t: "11:00", title: "Worked solution: slopes, ratios and what they mean" }
---

## The problem

[Lesson 22.2](../l02-the-long-context-cost-model/) modelled a decode step as reading the weights once plus the whole KV cache of the request: bytes ≈ W + n × (KV bytes per token). Step time should therefore grow linearly with context, and quantising the KV should halve the slope without touching the intercept ([Lesson 22.8](../l08-quantisation-and-sparse-reads/)).

You measure decode step time at depths of 0, 2K, 8K and 16K tokens, first with the default 16-bit KV cache and then with llama.cpp's 8-bit <code>q8_0</code> cache, and fit both.

Deliverables:

- <code>results/w22/decode.jsonl</code> and <code>results/w22/decode-q8.jsonl</code>;
- in <code>notes/w22.md</code>: both fitted lines, the doubling point (the context at which the step time is twice the short-context step) for each, and the ratio of the two slopes.

The question: **at what context does the decode step double with 16-bit KV and with 8-bit KV, and does the 8-bit slope come out near 8.5/16 of the 16-bit slope?**

## Before you start

Finish [Lab 22.1](../lab01-prefill-scaling/) first: you need the model file, the environment record and <code>analysis/w22_fit.py</code>. If you changed anything on the machine since (driver, build, power settings), record the environment again:

```bash
cd mlsys-testbed
bash env/capture.sh results/w22/env-decode.txt
```

Predict before you measure. For Qwen2.5-1.5B in Q8_0, decode reads about 1.64 GB of weights per token (the 1.89 GB file minus the input embedding table, which is only looked up), and 28,672 B of 16-bit KV per cached token. KV reads equal weight reads, which doubles the step, at 1.64×10<sup>9</sup> / 28,672 ≈ 57K tokens.

With q8_0 (8.5 bits per element, 15,232 B per token) the point moves to about 108K tokens. Both lie beyond the model's 32K native context: the doubling point is a property of the fitted line, not a context you will run.

## Steps

1. Run the 16-bit decode sweep. <code>-p 0 -n 64</code> times the generation of 64 tokens; <code>-d</code> fills the cache with that many tokens first. Set flash attention explicitly, because the 8-bit run needs it and only one variable may change between the two runs.

   ```bash
   B=third_party/llama.cpp/build/bin; M=models/qwen2.5-1.5b-instruct-q8_0.gguf
   $B/llama-bench -m $M -p 0 -n 64 -d 0,2048,8192,16384 -fa on -r 3 -o jsonl > results/w22/decode.jsonl
   ```

   Older builds take <code>-fa 1</code> instead of <code>-fa on</code>. On the CPU path use <code>-d 0,2048,4096,8192</code>. If your build has no <code>-d</code>, measure decode at depth with <code>llama-cli</code> on a long prompt instead, and take the generation speed it prints.

   <div class="expect">Four JSON lines with n_gen = 64 and n_depth = 0, 2048, 8192, 16384. Tokens per second fall as depth grows, but much less than prefill speed fell in Lab 22.1.</div>

2. Repeat with an 8-bit KV cache. The only change is the cache type for keys and values.

   ```bash
   $B/llama-bench -m $M -p 0 -n 64 -d 0,2048,8192,16384 -fa on -ctk q8_0 -ctv q8_0 -r 3 -o jsonl > results/w22/decode-q8.jsonl
   ```

   <div class="expect">Four lines with type_k and type_v equal to q8_0. The depth-0 speed is about the same as in step 1; the drop with depth is smaller.</div>

3. Optional: repeat once more with <code>-ctk q4_0 -ctv q4_0</code> into <code>decode-q4.jsonl</code> to see a third point on the slope-versus-bits line.

   ```bash
   $B/llama-bench -m $M -p 0 -n 64 -d 0,2048,8192,16384 -fa on -ctk q4_0 -ctv q4_0 -r 3 -o jsonl > results/w22/decode-q4.jsonl
   ```

   <div class="expect">An even smaller drop with depth. The fit script ignores this file unless you add it to the list in its main block.</div>

4. Fit all sweeps with the script from Lab 22.1 and copy the output into your notes.

   ```bash
   python3 analysis/w22_fit.py results/w22
   ```

   <div class="expect">Your prefill fit again, then two decode tables with a fitted line step(n) = d + e·n and a doubling point d/e for each cache type.</div>

5. Compute the slope ratio e(q8_0)/e(16-bit) and compare it with 8.5/16 = 0.53. Write the doubling points and the ratio in <code>notes/w22.md</code>.

   ```bash
   python3 -c "e16=float(input('16-bit slope (us per token): ')); e8=float(input('8-bit slope (us per token): ')); print('ratio', e8/e16, 'expected', 8.5/16)"
   ```

   <div class="expect">A ratio between about 0.5 and 0.8 on a GPU. See the worked solution for what values outside that range mean.</div>

## Check your result

- **The intercept d must agree between the two cache types** within a few percent. At depth 0 there is almost no KV to read, so the cache type should not matter. If it does, something else changed between the runs.
- **The intercept should be near W/BW.** On the Entry tier, 1.64 GB at 70% to 80% of 272 GB/s gives 7.5 to 8.6 ms. A much larger value suggests the model is partly on the CPU (check the GPU layer count in the JSON).
- **The slope e should be near KV bytes per token divided by achieved bandwidth**, about 0.15 µs per token on the Entry tier for 16-bit KV. A slope several times larger means attention, not memory traffic, dominates the step at depth (common on CPUs and with unoptimised kernels).
- **The 8-bit slope must be smaller than the 16-bit slope.** If it is not, check that type_k and type_v in the JSON really say q8_0.
- **Decode must slow down far less with context than prefill did.** At 16K, prefill tokens per second fell by tens of percent; the decode step should grow by roughly a quarter on a GPU.

## Worked solution

**1. Synthetic check of the decode fit.** Input: the synthetic records from <code>make_synth.py</code> in Lab 22.1 (seed 1; weights 1.64 GB, 70% of 272 GB/s, 16-bit and q8_0 KV, 2% noise; not a measurement). Output of <code>python3 analysis/w22_fit.py results/w22/synthetic</code>, decode part:

```text
decode (16-bit KV): context, step (ms), fit (ms)
      32     8.62     8.48
    2080     8.74     8.80
    8224     9.57     9.76
   16416    11.13    11.03
  step(n) = 8.477 ms + 0.1555 us*n ; doubling point d/e = 54,508 tokens
decode (8-bit KV): context, step (ms), fit (ms)
      32     8.64     8.64
    2080     8.88     8.79
    8224     9.10     9.25
   16416     9.93     9.86
  step(n) = 8.636 ms + 0.0748 us*n ; doubling point d/e = 115,459 tokens
```

The true values of this synthetic data are an intercept of 8.61 ms, slopes of 0.151 and 0.080 µs per token, and doubling points of about 57,200 and 107,700 tokens. The fit lands within about 3% to 7%, which is what 2% noise on four points allows. A doubling point is an extrapolation far beyond the sweep, so small slope errors move it a lot: report it with that caveat.

**2. How the decode fit works.**

1. <code>fit_decode</code> keeps records with <code>n_gen &gt; 0</code> and divides <code>avg_ns</code> by <code>n_gen</code> to get the time of one step.
2. It uses depth plus half the generated tokens as the context of the average step, because the cache grows from d to d + 64 during the test.
3. It fits a line by least squares and reports d/e, the context at which e·n equals d, so the step is twice its short-context value.

The depth prefill is not part of the timed test. If it were, the step at depth 16,384 would be seconds rather than milliseconds, which the check list would catch at once.

**3. The answers (derived from the cost model, not measured).**

- **16-bit KV.** The step doubles where KV bytes read equal weight bytes read: about 1.64×10<sup>9</sup> / 28,672 ≈ 57K tokens. Your measured value will be lower if attention is less efficient than a pure memory read, because then the slope is larger than bytes/bandwidth.
- **8-bit KV.** The slope should fall to about 8.5/16 = 0.53 of the 16-bit slope, and the doubling point should rise to about 108K tokens. A ratio above 0.53 (for example 0.65) means part of the per-token attention cost is not memory traffic: dequantisation work, or kernel overhead that does not shrink with bits. A ratio near 1 means you are compute-bound in attention at depth, which is common on CPUs; then KV quantisation saves memory but not time.
- **What it means for serving.** For this small model, the per-request KV term is a modest correction at 16K. For Qwen3-8B on the Cloud tier the same arithmetic gives a doubling point of about 108K tokens ([Lesson 22.2](../l02-the-long-context-cost-model/)), and models with fewer KV bytes per parameter push it further out. What doubles the step for everyone is a batch of several long requests, because each adds its own KV term: [Exercise 22.6](../ex06-decode-bandwidth-long-context/) works that case.

## Common mistakes

- **Changing flash attention together with the cache type.** Quantised V needs flash attention; if the 16-bit run used another kernel, you measured two changes at once. Set <code>-fa on</code> in both runs.
- **Dividing by the wrong count.** <code>avg_ns</code> covers all 64 generated tokens; the step time is <code>avg_ns / n_gen</code>.
- **Using depth alone as the context.** The cache grows during the test; use depth plus half the generated tokens, or the fit's intercept shifts slightly.
- **Trusting a doubling point without its caveat.** It extrapolates far beyond the measured range; give the slope and intercept too, so readers can judge.
- **A busy GPU.** A display, a browser or another job on the same GPU adds noise of the same size as the slope at small depths. Close them, and keep three or more repetitions.
