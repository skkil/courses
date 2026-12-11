---
course: "ml-systems"
week: 22
kind: "lab"
order: 4
title: "When the question arrives later: the price of eviction"
minutes: 22
summary: "Rerun the eviction harness with the question arriving after compression, plot accuracy against budget for both modes, and explain why the SnapKV-style policy behaves differently."
covers:
  - "Running the q-later mode, the setting of a cached document reused by a later turn"
  - "Plotting accuracy against budget per mode and a depth-by-budget heat map"
  - "Writing the explanation that answers the week's question"
needs:
  - "Lab 22.3 completed: bench/longctx/evict.py and the q-in-prompt rows in results/w22/evict.jsonl"
  - "Python 3.10+ with pandas and matplotlib for the plots (CPU only)"
  - "Same hardware as Lab 22.3; about 1 hour on a GPU, longer on the CPU path"
chapters:
  - { t: "0:00", title: "The serving scenario: compress first, ask later" }
  - { t: "2:00", title: "Running q-later and what changes in the code path" }
  - { t: "5:00", title: "The plotting script" }
  - { t: "9:00", title: "Reading the two panels and the heat map" }
  - { t: "14:00", title: "Worked solution: the paragraph and its reasoning" }
  - { t: "19:00", title: "When your result does not show the effect" }
---

## The problem

[Lesson 22.7](../l07-query-aware-eviction/) argued that query-aware eviction fails when a long document is compressed once and asked about later, and that SCBench found exactly this under multi-turn reuse. [Lab 22.3](../lab03-eviction-harness/) measured the best case, with the question in the prompt. Now you run the serving case: the document is prefilled and compressed first, and only then does the question arrive.

Deliverables:

- the q-later rows in <code>results/w22/evict.jsonl</code>;
- <code>analysis/w22_evict_plot.py</code>, <code>results/w22/evict-accuracy.png</code> (accuracy against budget, one panel per mode) and <code>results/w22/evict-snap-heatmap.png</code> (depth by budget for the SnapKV-style policy);
- in <code>notes/w22.md</code>: both plots and a paragraph explaining why the SnapKV-style policy behaves differently in the two modes, or, if it does not, why your setup failed to show it.

The question: **does the SnapKV-style policy keep its advantage when the question arrives after compression, and why?**

## Before you start

You need <code>bench/longctx/evict.py</code> and the q-in-prompt rows from Lab 22.3. Check that they are there:

```bash
cd mlsys-testbed
python3 -c "import pandas as pd; d=pd.read_json('results/w22/evict.jsonl', lines=True); print(d.groupby('mode').size())"
```

Use the same <code>--ctx</code>, <code>--budgets</code> and <code>--trials</code> as in Lab 22.3, so that the mode is the only variable that changes.

## Steps

1. Run the q-later mode. In this mode the cached context is the document alone, so the observation window is the document's last 32 tokens (filler), and the whole question is fed after the mask is applied.

   ```bash
   python3 bench/longctx/evict.py --mode q-later --ctx 4096
   ```

   CPU path:

   ```bash
   python3 bench/longctx/evict.py --mode q-later --ctx 2048 --budgets 128,256,512 --trials 3
   ```

   <div class="expect">The file gains as many q-later lines as it has q-in-prompt lines (300 with the defaults, 90 on the CPU path).</div>

2. Write the plotting script and save it as <code>analysis/w22_evict_plot.py</code>. It prints the accuracy table, draws accuracy against budget with one panel per mode (the full cache as a dashed reference line), and draws a depth-by-budget heat map for the SnapKV-style policy in each mode.

   ```python
   """Plot accuracy against KV budget for each eviction policy and mode (Week 22, Labs 3 and 4)."""
   import sys
   import pandas as pd
   import matplotlib
   matplotlib.use("Agg")
   import matplotlib.pyplot as plt

   path = sys.argv[1] if len(sys.argv) > 1 else "results/w22/evict.jsonl"
   df = pd.read_json(path, lines=True)
   ctx = int(df["ctx"].iloc[0])
   modes = [m for m in ["q-in-prompt", "q-later"] if m in set(df["mode"])]

   # 1. table: accuracy by mode, policy and budget, averaged over depths and trials
   acc = df.groupby(["mode", "policy", "budget"])["ok"].agg(["mean", "count"]).reset_index()
   print(acc.to_string(index=False))

   # 2. accuracy against budget, one panel per mode
   fig, axes = plt.subplots(1, len(modes), figsize=(5 * len(modes), 4), sharey=True, squeeze=False)
   for ax, mode in zip(axes[0], modes):
       sub = acc[acc["mode"] == mode]
       for policy, g in sub.groupby("policy"):
           if policy == "full":                       # full cache: one point, drawn as a reference line
               ax.axhline(g["mean"].iloc[0], color="gray", ls="--", label="full")
           else:
               g = g.sort_values("budget")
               ax.plot(g["budget"], g["mean"], marker="o", label=policy)
       ax.set_xscale("log", base=2); ax.set_ylim(-0.05, 1.05)
       ax.set_title(f"{mode}, ctx {ctx}"); ax.set_xlabel("KV budget (tokens kept)")
   axes[0][0].set_ylabel("pass-key accuracy"); axes[0][-1].legend()
   fig.tight_layout(); fig.savefig("results/w22/evict-accuracy.png", dpi=120)

   # 3. heat map of depth by budget for the SnapKV-style policy, one panel per mode
   snap = df[df["policy"] == "snap"]
   fig, axes = plt.subplots(1, len(modes), figsize=(5 * len(modes), 3.5), squeeze=False)
   for ax, mode in zip(axes[0], modes):
       piv = snap[snap["mode"] == mode].pivot_table(index="depth", columns="budget", values="ok", aggfunc="mean")
       im = ax.imshow(piv.values, vmin=0, vmax=1, cmap="viridis", aspect="auto")
       ax.set_xticks(range(len(piv.columns)), piv.columns); ax.set_yticks(range(len(piv.index)), piv.index)
       ax.set_xlabel("budget"); ax.set_ylabel("needle depth"); ax.set_title(f"snap, {mode}")
       for i in range(piv.shape[0]):
           for j in range(piv.shape[1]):
               ax.text(j, i, f"{piv.values[i, j]:.1f}", ha="center", va="center", color="w")
   fig.colorbar(im, ax=axes[0].tolist()); fig.savefig("results/w22/evict-snap-heatmap.png", dpi=120)
   print("wrote results/w22/evict-accuracy.png and results/w22/evict-snap-heatmap.png")
   ```

   <div class="expect">The file exists.</div>

3. Run it and open both images.

   ```bash
   python3 analysis/w22_evict_plot.py results/w22/evict.jsonl
   ```

   <div class="expect">A table with columns mode, policy, budget, mean and count, then the line "wrote results/w22/evict-accuracy.png and results/w22/evict-snap-heatmap.png". Each count equals depths × trials (30 with the defaults).</div>

4. Compare the two panels policy by policy and write down what changed between modes. Do the window and sink lines move? Does the snap line move?

   <div class="expect">Three short observations in your notes, one per evicting policy.</div>

5. Write the explanation paragraph in <code>notes/w22.md</code>. It must say what the observation window contained in each mode, what that did to the kept set, and what this means for a server that caches a compressed document and serves later questions from it.

   <div class="expect">One paragraph of five to eight sentences that a teammate could read without running the code.</div>

## Check your result

- **The full cache should score the same in both modes**, near 100%. In q-later mode the model receives the same document and the same question, only in two pieces.
- **Window and sink lines should be almost identical across modes.** Their kept set depends only on position, and the window moves by only about 15 tokens between modes (the length of the question). A large difference points to a bug or to too few trials.
- **The snap line should not be higher in q-later than in q-in-prompt** beyond noise. Seeing the question can only help selection.
- **The heat map's q-in-prompt panel should be bright across depths;** in q-later, any bright cell at depth 0.1 or 0.5 means the needle was kept without help from the question, which deserves an explanation.

## Worked solution

**1. How the script works.**

1. It loads all rows and averages <code>ok</code> by mode, policy and budget; <code>count</code> shows how many trials stand behind each number.
2. Each mode gets a panel. The full policy, which runs once per trial, is drawn as a dashed line; the other policies are lines over the budget on a log-2 axis, so 256, 512 and 1,024 are evenly spaced.
3. The heat map pivots the snap rows into a depth-by-budget grid per mode and writes each cell's accuracy on it.

**2. What to expect (derived from the mechanism, not measured).** Window and sink depend only on position, so both modes should match the geometric ceiling derived in Lab 22.3: at most 0, 1/3 and 1/3 for budgets of 256, 512 and 1,024 tokens.

The interesting line is snap. In q-in-prompt mode the observation window holds the question; in q-later mode it holds the last 32 tokens of filler ("The sun is yellow. Here we go again.").

The scores now measure what the filler attends to: mostly the attention sinks, nearby filler and repeated patterns. Nothing in the window asks about a pass key.

There are two possible outcomes, and both teach something.

- **Snap drops toward the window and sink lines,** typically keeping the needle only when it is near the end (depth 0.9), where the recent observation window and pooling cover it. This is the next-question failure in miniature: the selection was made for a question that never came, and the real question finds its evidence evicted.
- **Snap stays high in q-later too.** The needle is the only novel text in a highly repetitive filler, and the score sums attention over all 28 layers and all heads. Some heads attend to unusual tokens whatever the query, so a salient needle can survive without help from the question. That does not mean the method is safe: it means this needle is too easy. Make the test harder before drawing a conclusion: use varied real text as filler, insert several similar distractor keys, or ask about a fact that is not lexically unusual.

**3. A model answer paragraph.**

"With the question in the prompt, the SnapKV-style policy kept the needle at every budget we tried, because its observation window contained the words 'pass key' and those words attend strongly to the needle. When the document was compressed before the question arrived, the observation window contained only filler, the scores reflected what filler attends to, and the needle survived only when it sat near the end of the document. Window and sink were unaffected by the mode, because they select by position, and both stayed at the geometric ceiling of one depth in three. The lesson for serving is that query-aware compression is tuned to the question present at compression time. A server that caches a compressed document and answers later questions from it will see the second question fail even when the first one looked lossless. This is the multi-turn degradation SCBench reports, reproduced on a 1.5B model at 4K tokens."

Replace the second and third sentences with your own numbers; if your snap line stayed high, write the second outcome above instead and say how you would make the test harder.

**4. Where this leads.** The first open problem on the week page asks for a cache that survives the next question; its first experiment extends this harness to three questions per document and compares a hybrid of 8-bit full KV with a small SnapKV-selected subset at equal bytes. The second asks whether attention mass on evicted positions, which this mask-based harness can compute exactly, predicts wrong answers. See the [open problems](../#open-problems).

## Common mistakes

- **Changing two variables.** If the q-later run used a different <code>--ctx</code>, budgets or trial count than the q-in-prompt run, the comparison mixes effects. Keep everything but <code>--mode</code> fixed.
- **Too few trials to see a difference.** With 3 trials per depth, one flipped answer moves a cell by 0.33. Say so in your notes, or run more trials on a GPU.
- **Averaging over depths only.** The line plot hides where the needle was; the heat map shows it. Read both before you write the paragraph.
- **Reading a high snap line as proof of safety.** One easy, lexically unusual needle is the needle-test trap of [Lesson 22.11](../l11-evaluating-long-context/). Harden the test before you conclude anything.
- **Forgetting the environment record for the Python part.** Add the torch and transformers versions (Lab 22.3, Before you start) if you changed environments between the two runs.
