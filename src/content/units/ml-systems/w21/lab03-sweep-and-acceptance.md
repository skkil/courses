---
course: "ml-systems"
week: 21
kind: "lab"
order: 3
title: "Sweep draft length and draft type, and read acceptance"
minutes: 18
summary: "Run a draft model with 4 and 8 draft tokens and n-gram lookup on both prompt sets at concurrency 1 to 8, and turn the server's statistics into a per-position acceptance rate."
covers:
  - "Three speculation configurations measured exactly like the baseline"
  - "Acceptance per configuration and prompt set from the server log"
  - "Converting the log's accepted-over-generated rate into the model's per-position α"
needs:
  - "Labs 1 and 2: the pinned build, both models, the prompt files, load.py and sweep.sh, and the baseline rows"
  - "Entry tier GPU or better, or Apple Silicon; CPU-only path: the 1.7B target with CONCS and MAXTOK reduced"
  - "Python 3.10+"
  - "About 90 minutes, most of it waiting for the sweeps"
chapters:
  - { t: "0:00", title: "The task: three configurations, one variable at a time" }
  - { t: "1:30", title: "Run the draft-model sweeps" }
  - { t: "5:00", title: "Run the n-gram sweep" }
  - { t: "7:00", title: "What the log's acceptance rate does and does not mean" }
  - { t: "10:30", title: "Worked solution: from log lines to α" }
  - { t: "15:30", title: "Common mistakes" }
---

## The problem

You now have a baseline (Lab 2) and a measured draft cost c (Lab 1). This problem measures the third parameter of [Lesson 4](../l04-the-speedup-model/)'s model, the acceptance rate, for three configurations, changing one variable at a time:

| Tag | Speculation | What changes against the previous row |
|---|---|---|
| none | off | (Lab 2's baseline) |
| draft4 | draft model, at most 4 draft tokens | speculation on |
| draft8 | draft model, at most 8 draft tokens | draft length |
| ngram | n-gram lookup, no draft model | draft type |

The server's log reports acceptance as accepted draft tokens over generated draft tokens. That is not the per-position α of the model: [Exercise 5](../ex05-reading-an-acceptance-log/) shows how a long draft drags the ratio down even when early positions are accepted often. So you will also convert the log's numbers into α.

**Deliverable.**

- <code>results/w21/server-draft4.log</code>, <code>server-draft8.log</code>, <code>server-ngram.log</code> and their per-prompt-set slices <code>accept-*-free.log</code> and <code>accept-*-grounded.log</code>.
- 24 more rows in <code>results/w21/load.jsonl</code>.
- In <code>notes/w21.md</code>: a table of acceptance by configuration and prompt set, with the log's rate, the draft tokens per round and the per-position α.

**Question to answer:** how much does acceptance differ between free-form and grounded prompts for each configuration, and does doubling the draft length change the per-position α or only the log's rate?

## Before you start

Check that Lab 2's outputs exist and that the server is not still running:

```bash
cd mlsys-testbed
B=third_party/llama.cpp/build/bin; D=models/Qwen3-0.6B-Q8_0.gguf
ls bench/specdec/{free.txt,grounded.txt,load.py,sweep.sh} results/w21/server-none.log
grep -c '"tag": "none"' results/w21/load.jsonl      # 8 on a GPU (6 on the CPU path)
curl -s http://127.0.0.1:8080/health || echo "port free"
```

Use the same machine state as the baseline: same build, same power mode, nothing else on the GPU.

## Steps

1. Run the draft model with at most 4 draft tokens. The flags after the tag are passed to llama-server unchanged.

   ```bash
   bash bench/specdec/sweep.sh draft4 -md $D --spec-type draft-simple --spec-draft-n-max 4
   # CPU-only path: prefix the command with  T=models/Qwen3-1.7B-Q4_K_M.gguf CONCS="1 2 4" MAXTOK=128
   ```

   <div class="expect">Eight JSON lines with tag "draft4", and two new slices, results/w21/accept-draft4-free.log and accept-draft4-grounded.log, each containing one "draft acceptance rate = ..." line per request and "statistics draft: ..." lines.</div>

2. Run the draft model with at most 8 draft tokens. Only the draft length changes.

   ```bash
   bash bench/specdec/sweep.sh draft8 -md $D --spec-type draft-simple --spec-draft-n-max 8
   ```

   <div class="expect">Eight JSON lines with tag "draft8" and two more slices.</div>

3. Run n-gram lookup with no draft model. It drafts only when it finds a match, so allow long drafts.

   ```bash
   bash bench/specdec/sweep.sh ngram --spec-type ngram-simple --spec-draft-n-max 16
   ```

   <div class="expect">Eight JSON lines with tag "ngram". The statistics lines are named after the implementation, for example "statistics ngram_simple: ...". On free prompts you will see few drafts; on grounded prompts many.</div>

4. Look at the raw lines once, to see what the server reports.

   ```bash
   grep -E "draft acceptance rate|statistics" results/w21/server-draft4.log | tail -n 5
   ```

   <div class="expect">Lines in the format "draft acceptance rate = 0.57576 (  171 accepted /   297 generated)" and "statistics draft: #calls = ..., #gen drafts = ..., #acc drafts = ..., #gen tokens = ..., #acc tokens = ...". The #gen tokens field includes rejected tokens.</div>

5. Write <code>analysis/acceptance.py</code> and run it on the results folder.

   ```python
   """Acceptance per configuration and prompt set from the log slices written by sweep.sh.
   Usage: python3 analysis/acceptance.py results/w21"""
   import glob, os, re, sys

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

   if __name__ == "__main__":
       print(f"{'config':8} {'prompts':9} {'accepted':>9} {'generated':>9} {'rate':>6} {'draft/round':>11} {'alpha':>6}")
       for p in sorted(glob.glob(os.path.join(sys.argv[1], "accept-*-*.log"))):
           tag, fset = os.path.basename(p)[len("accept-"):-4].rsplit("-", 1)
           acc, gen, g = acceptance(p)
           if tag == "none" or gen == 0:
               continue
           g = g or float(re.sub(r"\D", "", tag) or 4)
           print(f"{tag:8} {fset:9} {acc:9d} {gen:9d} {acc/gen:6.3f} {g:11.2f} {alpha_from(acc/gen, g):6.3f}")
   ```

   ```bash
   python3 analysis/acceptance.py results/w21
   ```

   <div class="expect">Six rows (three configurations times two prompt sets) with the log's rate, the average draft tokens per round and the per-position alpha. Copy the table into notes/w21.md.</div>

## Check your result

- For each configuration, grounded prompts should have higher acceptance than free prompts. If they do not, check that answers are not starting with a reasoning block (Lab 2's pitfall).
- For the draft model, the log's rate for draft8 should be lower than for draft4 on the same prompt set, while the per-position α should be about the same. A long draft lowers the rate; it does not make the draft worse.
- The per-position α must be at least the log's rate, because the rate averages over positions that are reached less and less often.
- For n-gram lookup on free prompts, expect very few accepted tokens (little to copy); on grounded prompts, expect a high α. If n-gram acceptance on grounded prompts is low, check that the rename prompts actually produced the function again (read one answer).
- The draft tokens per round for draft4 and draft8 should be close to 4 and 8. If they are much lower, your build stops drafts early (for example a non-zero <code>--spec-draft-p-min</code> default); note it, because the model's γ is then the average draft length.

## Worked solution

**What the script does, in steps.**

1. It reads each log slice that <code>sweep.sh</code> wrote, one per configuration and prompt set.
2. It sums the accepted and generated counts of every per-request "draft acceptance rate" line. The ratio ρ = accepted / generated is the log's rate.
3. From the last "statistics" line it takes #gen tokens / #gen drafts, the average number of draft tokens per round, γ. Using a ratio makes the result the same whether the counters are cumulative over the server's life or per request.
4. It converts ρ into the per-position α of Lesson 4. If every round drafts γ tokens and each position is accepted with probability α given the previous one was, the expected accepted draft tokens per round is α + α<sup>2</sup> + ... + α<sup>γ</sup>. The log's rate is that sum divided by γ. The script solves for α by bisection.

**Checking the estimator on synthetic logs.** We cannot run your GPU here, so we checked the script on synthetic log slices: lines in the server's format, generated by simulating rounds with known per-position acceptance (0.55 on free and 0.80 on grounded prompts for the draft model, γ = 4 and 8; 0.20 and 0.70 for n-gram lookup with γ = 16). These are not measurements. The script printed:

```
config   prompts    accepted generated   rate draft/round  alpha
draft4   free           8094     29332  0.276        4.00  0.548
draft4   grounded      10868     18388  0.591        4.00  0.800
draft8   free           8359     56504  0.148        8.00  0.544
draft8   grounded      11949     28440  0.420        8.00  0.802
ngram    free           3028    197568  0.015       16.00  0.197
ngram    grounded      10746     75264  0.143       16.00  0.696
```

It recovers the α that generated the data to within simulation noise. It also shows the trap of the raw rate: on the same text, the rate falls from 0.591 to 0.420 when γ goes from 4 to 8, while α stays at 0.80. (In this synthetic run every n-gram round drafts 16 tokens; a real n-gram drafter drafts only on a match, so your n-gram rows will show fewer generated tokens and a different draft length per round.)

**What to expect on your machine (derived, not measured).**

- *Draft model, free prompts:* moderate acceptance. With the Lab 1 predictions, an α near 0.5 to 0.65 means draft4 gives a small gain or none, and draft8 is slower than the baseline.
- *Draft model, grounded prompts:* higher α, because rewritten functions and quoted phrases are easy for a small model of the same family.
- *N-gram lookup, free prompts:* almost nothing to copy; the drafter rarely proposes anything. Its cost is near zero, so it should neither help nor hurt much.
- *N-gram lookup, grounded prompts:* long accepted runs whenever the answer copies the prompt. This is the configuration most likely to show the largest speedup of the week.

**Answers to the deliverable questions.** Write down, from your table: the free-versus-grounded gap in α for each configuration (expect it to be largest for n-gram lookup), and whether draft8's α matches draft4's (it should, within noise, while its log rate is lower). If draft8's α is clearly lower, the independence assumption is failing: acceptances are correlated, and long drafts reach positions after a "topic shift" more often ([Lesson 8](../l08-speculation-inside-the-engine/)).

## Common mistakes

- **Reading the log's rate as α.** The rate divides by all generated draft tokens, including late positions that are rarely reached. Fix: convert with the script, or compare configurations only at the same γ.
- **Mixing prompt sets in one acceptance number.** One server log covers both prompt sets. Fix: use the per-prompt-set slices that <code>sweep.sh</code> writes, not the whole log.
- **Leaving the previous server running.** The new server cannot bind port 8080 and the sweep measures the old configuration. Fix: <code>sweep.sh</code> stops its own server; if you started one by hand, stop it before the next sweep.
- **Changing the draft offload between runs.** If the draft lands on the CPU in one run, its c changes and the comparison is broken. Fix: check the server log's model-loading lines for where the draft's layers went, and set <code>--spec-draft-ngl</code> explicitly if needed.
- **Too few requests.** With 4 requests per worker at concurrency 1, acceptance rests on 4 answers. Fix: if the numbers look noisy, raise the 4 in <code>load.py</code>'s worker call and re-run all configurations, including the baseline.
