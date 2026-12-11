---
course: "ml-systems"
week: 21
kind: "lab"
order: 1
title: "Set up llama.cpp speculation and measure the draft cost"
minutes: 16
summary: "Pin and build llama.cpp, pick a target and a draft with the same tokenizer, and measure the relative draft cost c that the speedup model needs."
covers:
  - "A pinned llama.cpp build and an environment record"
  - "A target and draft model pair with recorded file sizes"
  - "The bytes ratio and the measured draft cost c"
  - "A first prediction of the speedup from S(α, γ, c)"
needs:
  - "Entry tier GPU or better, or Apple Silicon (Metal build); CPU-only path: any machine with 16 GB RAM and the smaller model pair"
  - "Project A layout (mlsys-testbed/ with env/, bench/, analysis/, results/, notes/, third_party/)"
  - "Python 3.10+ with pandas; git, cmake and a C++ compiler; about 4 GB of disk for models"
  - "About 60 minutes"
chapters:
  - { t: "0:00", title: "The task: the one number the model needs before any experiment" }
  - { t: "1:30", title: "Pin, build and check the speculation flags" }
  - { t: "5:00", title: "Choose and download a target and a draft" }
  - { t: "8:00", title: "Measure c with llama-bench" }
  - { t: "11:30", title: "Worked solution: reading c and predicting the speedup" }
  - { t: "14:30", title: "Common mistakes" }
---

## The problem

The speedup model of [Lesson 4](../l04-the-speedup-model/) has three inputs: acceptance α, draft length γ and relative draft cost c. You choose γ. Labs 2 and 3 measure α. This problem measures c, and sets up everything the later problems reuse: a pinned llama.cpp build, an environment record and a target and draft model pair with the same tokenizer.

[Lesson 8](../l08-speculation-inside-the-engine/) predicted that a small draft's measured c is often above its weight-bytes ratio, because fixed per-step overheads do not shrink with the model. You test that prediction here.

**Deliverable.**

- <code>results/w21/env.txt</code> (environment record) and the pinned llama.cpp tag in <code>notes/w21.md</code>.
- <code>results/w21/bench-target.csv</code> and <code>results/w21/bench-draft.csv</code> from llama-bench.
- In <code>notes/w21.md</code>: the two file sizes, the bytes ratio, the measured c, and the speedup S that Lesson 4's formula predicts for γ = 4 at α = 0.6 and α = 0.8 with your c.

**Question to answer:** is your measured c close to the bytes ratio, or well above it, and what speedup does that allow at best?

## Before you start

You need the Project A repository from earlier weeks. All commands run from its root:

```bash
cd mlsys-testbed
ls env/capture.sh third_party/ results/ notes/
```

If <code>third_party/llama.cpp</code> does not exist yet (it was cloned in [Week 2](../../w02/)), clone it:

```bash
git clone https://github.com/ggml-org/llama.cpp third_party/llama.cpp
```

For downloads you need the Hugging Face command-line client (<code>pip install -U huggingface_hub</code> in your Python environment), which provides <code>hf</code>; older versions call it <code>huggingface-cli</code>.

## Steps

1. Record the environment first, so that every number in this week has a machine state next to it.

   ```bash
   mkdir -p results/w21 notes
   bash env/capture.sh results/w21/env.txt
   ```

   <div class="expect">results/w21/env.txt exists and lists your GPU (or CPU), driver and OS versions, as in earlier weeks.</div>

2. Pin llama.cpp to a recent release tag and record it. Speculation flags were renamed in recent releases, so an old checkout will not accept this week's commands.

   ```bash
   cd third_party/llama.cpp
   git fetch --tags
   TAG=$(git tag --sort=-creatordate | head -n 1)
   git checkout "$TAG"
   cd ../..
   echo "llama.cpp tag: $TAG" >> notes/w21.md
   ```

   <div class="expect">notes/w21.md has a line such as "llama.cpp tag: b" followed by a number. Keep this tag for every problem this week.</div>

3. Build. Use the CUDA build on an NVIDIA GPU, the default build on Apple Silicon (Metal is on by default) and the default build for the CPU-only path.

   ```bash
   cd third_party/llama.cpp
   cmake -B build -DGGML_CUDA=ON          # NVIDIA GPU; drop -DGGML_CUDA=ON for CPU-only or Apple Silicon
   cmake --build build --config Release -j
   cd ../..
   B=third_party/llama.cpp/build/bin
   ls $B/llama-server $B/llama-bench
   ```

   <div class="expect">Both binaries exist. The build takes a few minutes; the CUDA build is the slowest.</div>

4. Check the speculation flags on your build. The commands this week were checked against llama.cpp's docs/speculative.md in late November 2026: <code>--spec-type</code> (values include <code>draft-simple</code>, <code>draft-eagle3</code>, <code>ngram-simple</code>, <code>ngram-mod</code>), <code>-md</code> for the draft model, <code>--spec-draft-n-max</code> (default 3), <code>--spec-draft-n-min</code> and <code>--spec-draft-p-min</code>. Older flags such as <code>--draft-max</code> are gone.

   ```bash
   $B/llama-server --help | grep -iE "spec|draft"
   ```

   <div class="expect">Lines for --spec-type, --spec-draft-n-max, --spec-draft-n-min, --spec-draft-p-min, -md (--spec-draft-model) and draft offload options such as --spec-draft-ngl. If a name differs on your build, use your build's name everywhere this week and note it.</div>

5. Download a target and a draft from the same family, with the same tokenizer. GPU and Apple Silicon: Qwen3-4B at Q4_K_M as target and Qwen3-0.6B at Q8_0 as draft, from the official GGUF releases. CPU-only path: Qwen3-1.7B at Q4_K_M as target with the same 0.6B draft. Check the exact file names on each model page before downloading.

   ```bash
   mkdir -p models
   hf download Qwen/Qwen3-4B-GGUF Qwen3-4B-Q4_K_M.gguf --local-dir models
   hf download Qwen/Qwen3-0.6B-GGUF Qwen3-0.6B-Q8_0.gguf --local-dir models
   # CPU-only path, instead of the 4B target:
   # hf download Qwen/Qwen3-1.7B-GGUF Qwen3-1.7B-Q4_K_M.gguf --local-dir models
   ls -l models/*.gguf
   ```

   <div class="expect">Roughly 2.5 GB for the 4B Q4_K_M file, roughly 0.65 GB for the 0.6B Q8_0 file and roughly 1.1 GB for the 1.7B Q4_K_M file (estimates from parameter counts; your exact sizes will differ a little).</div>

6. Benchmark the decode speed of each model alone, with the same settings the server will use, and compute c. Here c is the time per draft token divided by the time per target token, which equals the target's tokens/s divided by the draft's.

   ```bash
   T=models/Qwen3-4B-Q4_K_M.gguf; D=models/Qwen3-0.6B-Q8_0.gguf   # CPU path: T=models/Qwen3-1.7B-Q4_K_M.gguf
   $B/llama-bench -m $T -p 0 -n 128 -r 5 -o csv > results/w21/bench-target.csv
   $B/llama-bench -m $D -p 0 -n 128 -r 5 -o csv > results/w21/bench-draft.csv
   python3 analysis/c_from_bench.py results/w21/bench-target.csv results/w21/bench-draft.csv
   ```

   The script <code>analysis/c_from_bench.py</code> is in the worked solution below; write it before running this step.

   <div class="expect">Three lines: the target's and the draft's tokens/s and sizes, then "bytes ratio = ... measured c = ...". The draft runs several times faster than the target.</div>

7. Write the numbers and your prediction into <code>notes/w21.md</code> (see the worked solution for a template).

## Check your result

- The bytes ratio should be about 0.26 for the GPU pair (0.6B at Q8_0 against 4B at Q4_K_M) and about 0.6 for the CPU pair. If it is far off, you downloaded a different quantisation.
- The measured c should be at least the bytes ratio. A c below the bytes ratio means the two runs used different settings (for example the draft on the GPU and the target partly on the CPU).
- The target's decode speed should be in the range the roofline predicts: at most bandwidth divided by file size. On the Entry tier, 272 GB/s / 2.5 GB is about 110 tokens/s as an upper bound; a measured value of half to most of that is normal.
- Repetitions should agree: llama-bench's stddev_ts column should be a few percent of avg_ts. If not, something else is using the machine.

## Worked solution

**The script.** Save as <code>analysis/c_from_bench.py</code>:

```python
"""Relative draft cost c from two llama-bench CSV files (decode test only)."""
import sys
import pandas as pd

def decode_row(path):
    df = pd.read_csv(path)
    row = df[(df.n_prompt == 0) & (df.n_gen > 0)].iloc[0]
    return row

t, d = decode_row(sys.argv[1]), decode_row(sys.argv[2])
c = t.avg_ts / d.avg_ts                       # time per draft token / time per target token
size_ratio = d.model_size / t.model_size
print(f"target {t.model_filename}: {t.avg_ts:.1f} tok/s, {t.model_size/1e9:.2f} GB")
print(f"draft  {d.model_filename}: {d.avg_ts:.1f} tok/s, {d.model_size/1e9:.2f} GB")
print(f"bytes ratio = {size_ratio:.2f}   measured c = {c:.2f}")
```

**How it works.**

1. llama-bench writes one CSV row per test. With <code>-p 0 -n 128</code> there is only a decode test (n_prompt = 0, n_gen = 128); the filter picks it.
2. <code>avg_ts</code> is the average tokens per second over the 5 repetitions. Time per token is its inverse, so c = (1/draft_ts) / (1/target_ts) = target_ts / draft_ts.
3. <code>model_size</code> is the weight bytes llama-bench loaded; their ratio is the first estimate of c from step 5.

**What to expect, derived (not measured).** From parameter counts and bits per weight: 4.0 × 10<sup>9</sup> × 4.9 / 8 ≈ 2.45 GB for the 4B target and 0.6 × 10<sup>9</sup> × 8.5 / 8 ≈ 0.64 GB for the 0.6B draft (Q8_0 stores 8.5 bits per weight), a bytes ratio of about 0.26. For the CPU pair, 1.7 × 10<sup>9</sup> × 4.9 / 8 ≈ 1.04 GB, a ratio of about 0.61.

If decode were purely bandwidth-bound, c would equal the bytes ratio. Lesson 8 predicts it will be higher: a 0.6B model still runs one sequence of kernels per layer, and its step is too short to hide launch and synchronisation costs. On a GPU, a measured c between 0.3 and 0.5 is a plausible outcome; on a CPU the overheads are smaller relative to the step, so c should sit closer to the bytes ratio.

**Predicting the speedup.** Plug your c into Lesson 4's formula for γ = 4:

```python
S = lambda a, g, c: (1 - a ** (g + 1)) / ((1 - a) * (g * c + 1))
for c in (0.26, 0.35, 0.5, 0.61):
    print(c, [round(S(a, 4, c), 2) for a in (0.6, 0.8)])
```

This prints (run with Python 3.13 for this page):

```
0.26 [1.13, 1.65]
0.35 [0.96, 1.4]
0.5 [0.77, 1.12]
0.61 [0.67, 0.98]
```

**Answers to the deliverable questions.**

- If your c is close to 0.26, the draft model can pay on easy text (about 1.65x at α = 0.8) and barely breaks even on hard text (about 1.1x at α = 0.6).
- If your c is 0.35 to 0.5, the draft model only pays where acceptance is high, and γ = 4 is already too long for free-form chat; expect Lab 3's free-form ratios near or below 1.
- On the CPU pair (c around 0.6), a separate draft model cannot pay even at α = 0.8 with γ = 4. Only the n-gram lookup, with c ≈ 0, can help there, and only on copy-heavy prompts. This is itself a result to explain in your notes.

A template for <code>notes/w21.md</code>:

```markdown
## Lab 1: draft cost
- llama.cpp tag: (from step 2)
- target: Qwen3-4B-Q4_K_M.gguf, size ... GB, decode ... tok/s
- draft: Qwen3-0.6B-Q8_0.gguf, size ... GB, decode ... tok/s
- bytes ratio ...; measured c ...
- predicted S at gamma = 4: alpha 0.6 -> ..., alpha 0.8 -> ...
- why c differs from the bytes ratio: ...
```

## Common mistakes

- **Different offload settings for the two models.** If the draft runs on the GPU and the target partly on the CPU (or the reverse), c is meaningless. Fix: check the llama-bench output columns for the GPU layers and keep them identical, or pass the same <code>-ngl</code> to both runs.
- **Measuring prompt processing instead of decode.** Without <code>-p 0</code> llama-bench also runs a 512-token prompt test, which is compute-bound and much faster per token. Fix: filter on n_prompt = 0 (the script does) or pass <code>-p 0</code>.
- **Mismatched tokenizers.** A draft from another family cannot be verified position by position, and llama-server will refuse it or accept nothing. Fix: use two models of the same family and release.
- **An unpinned build.** Pulling a newer llama.cpp halfway through the week can rename flags and change performance. Fix: record the tag in step 2 and rebuild only if you restart all measurements.
- **A busy machine.** A browser playing video or another job on the GPU inflates stddev_ts. Fix: close other GPU users and repeat if the spread is above a few percent.
