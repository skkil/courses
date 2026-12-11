---
course: "ml-systems"
week: 22
kind: "lab"
order: 3
title: "Build the eviction harness and test the best case"
minutes: 25
summary: "Build a pass-key test that emulates four KV policies with an attention mask, and measure their accuracy when the question is already in the prompt at compression time."
covers:
  - "Emulating KV eviction exactly with an attention mask"
  - "Implementing full, window, sink-plus-window and SnapKV-style policies"
  - "Running the best-case mode, q-in-prompt, and predicting its outcome"
needs:
  - "Any machine with Python 3.10+, PyTorch and transformers; a GPU is faster but not required"
  - "CPU path: --ctx 2048 --budgets 128,256,512 --trials 3 (slow but complete); Apple Silicon: the mps device after a one-line edit, or CPU"
  - "About 3 GB of disk for the model weights and 1.5 hours (much less on a GPU)"
chapters:
  - { t: "0:00", title: "The experiment: a pass key, four policies, two modes" }
  - { t: "2:30", title: "Emulating eviction with a mask" }
  - { t: "5:30", title: "The script, function by function" }
  - { t: "13:00", title: "Smoke test and the q-in-prompt run" }
  - { t: "17:00", title: "Predicting the window and sink results from geometry" }
  - { t: "21:00", title: "Worked solution: reading the table" }
---

## The problem

Lessons [22.6](../l06-sinks-and-heavy-hitters/) and [22.7](../l07-query-aware-eviction/) described four ways to fill a KV budget: keep everything, keep a recent window, keep sinks plus a window (StreamingLLM), or let an observation window choose (SnapKV). In this lab problem you build a harness that tests all four on a pass-key task, and you run the **best case** for query-aware eviction: the question is part of the prompt when the cache is compressed, as in most papers.

The task: a 5-digit pass key is hidden at a depth of 10%, 50% or 90% in a 4,096-token filler text, the cache is cut to a budget of 256, 512 or 1,024 tokens, and the model must produce the key.

Deliverables:

- <code>bench/longctx/evict.py</code>;
- <code>results/w22/evict.jsonl</code> with the q-in-prompt rows;
- in <code>notes/w22.md</code>: the accuracy table by policy and budget, and your prediction for the window and sink rows written **before** you look at the results.

The question: **in the q-in-prompt mode, how does accuracy depend on policy and budget, and do the window and sink rows match the prediction from needle position alone?**

## Before you start

Install PyTorch and transformers in the testbed's Python environment, following each project's install page for your platform, then add both versions to the environment record. The script uses <code>torch_dtype</code>, <code>attn_implementation</code>, <code>past_key_values</code> and <code>output_attentions</code>, which were stable across recent 4.x releases of transformers; if a later version renames an argument (for example <code>torch_dtype</code> to <code>dtype</code>), follow its deprecation message.

```bash
cd mlsys-testbed
python3 -c "import torch, transformers; print('torch', torch.__version__, 'transformers', transformers.__version__, 'cuda', torch.cuda.is_available())" >> results/w22/env.txt
tail -1 results/w22/env.txt
```

The script downloads Qwen/Qwen2.5-1.5B-Instruct (the same model as Labs 22.1 and 22.2, in its original 16-bit form) on first use.

## Steps

1. Understand the trick before you write code. The script uses eager attention so that attention weights are available, and it **emulates eviction with an attention mask**: evicted positions are masked for every layer and head. The model then computes exactly what it would compute with those entries deleted, so the quality effect is reproduced exactly. It saves no memory, which is fine for an experiment about quality.

   <div class="expect">You can explain why masking a position in every layer is equivalent to deleting its KV entries, and why it does not save memory.</div>

2. Write the harness and save it as <code>bench/longctx/evict.py</code>.

   ```python
   import argparse, json, random, torch, torch.nn.functional as F
   from transformers import AutoModelForCausalLM, AutoTokenizer
   p = argparse.ArgumentParser()
   p.add_argument("--model", default="Qwen/Qwen2.5-1.5B-Instruct")
   p.add_argument("--ctx", type=int, default=4096)
   p.add_argument("--budgets", default="256,512,1024")
   p.add_argument("--policies", default="full,window,sink,snap")
   p.add_argument("--mode", default="q-in-prompt")        # q-in-prompt | q-later
   p.add_argument("--depths", default="0.1,0.5,0.9")
   p.add_argument("--trials", type=int, default=10)
   p.add_argument("--obs", type=int, default=32)          # observation window (SnapKV-style)
   p.add_argument("--out", default="results/w22/evict.jsonl")
   a = p.parse_args()
   dev = "cuda" if torch.cuda.is_available() else "cpu"
   dt = torch.bfloat16 if dev == "cuda" else torch.float32
   tok = AutoTokenizer.from_pretrained(a.model)
   m = AutoModelForCausalLM.from_pretrained(a.model, torch_dtype=dt,
                                            attn_implementation="eager").to(dev).eval()
   enc = lambda s: tok(s, add_special_tokens=False).input_ids
   FILL = enc("The grass is green. The sky is blue. The sun is yellow. Here we go again. " * 1000)
   QUESTION = enc(" Question: what is the pass key mentioned above? Answer: The pass key is")

   def make(depth, rng):
       key = str(rng.randint(10000, 99999))
       needle = enc(f" The pass key is {key}. Remember it, {key} is the pass key. ")
       n_fill = a.ctx - len(needle) - len(QUESTION)
       start = rng.randint(0, len(FILL) - n_fill - 1)
       body = FILL[start:start + n_fill]
       cut = int(depth * n_fill)
       return body[:cut] + needle + body[cut:], key

   def keep_set(n, budget, policy, score):
       if policy == "full" or budget >= n:
           return torch.ones(n, dtype=torch.long, device=dev)
       keep = torch.zeros(n, dtype=torch.long, device=dev)
       if policy == "window":
           keep[n - budget:] = 1
       elif policy == "sink":                                # StreamingLLM: 4 sink tokens + recent window
           keep[:4] = 1; keep[n - (budget - 4):] = 1
       elif policy == "snap":                                # SnapKV-lite: pooled scores + observation window
           s = F.max_pool1d(score[None, None], 7, stride=1, padding=3)[0, 0]
           s[n - a.obs:] = float("inf")
           keep[torch.topk(s, budget).indices] = 1
       return keep

   @torch.inference_mode()
   def run(ctx_ids, tail_ids, budget, policy):
       # prefill everything except tail_ids with full attention, scoring keys from the last obs window
       ids = torch.tensor([ctx_ids], device=dev)
       o1 = m(ids[:, :-a.obs], use_cache=True)
       o2 = m(ids[:, -a.obs:], past_key_values=o1.past_key_values, use_cache=True, output_attentions=True)
       n = ids.shape[1]
       score = sum(x[0, :, :, :n].float().sum(dim=(0, 1)) for x in o2.attentions)
       mask = keep_set(n, budget, policy, score)
       pkv, past, out = o2.past_key_values, n, []
       step = torch.tensor([tail_ids], device=dev)
       for _ in range(8):                                    # tail first, then greedy tokens
           L = step.shape[1]
           am = torch.cat([mask, torch.ones(past - n + L, dtype=torch.long, device=dev)])[None]
           pos = torch.arange(past, past + L, device=dev)[None]
           o = m(step, past_key_values=pkv, attention_mask=am, position_ids=pos, use_cache=True)
           pkv, past = o.past_key_values, past + L
           nxt = o.logits[:, -1].argmax(-1, keepdim=True)
           out.append(nxt.item()); step = nxt
       return tok.decode(out)

   rng = random.Random(0)
   with open(a.out, "a") as f:
       for depth in map(float, a.depths.split(",")):
           for t in range(a.trials):
               doc, key = make(depth, rng)
               if a.mode == "q-in-prompt":                   # question known at prefill (best case)
                   ctx_ids, tail = doc + QUESTION[:-1], QUESTION[-1:]
               else:                                         # question arrives after compression
                   ctx_ids, tail = doc, QUESTION
               for policy in a.policies.split(","):
                   for b in map(int, a.budgets.split(",")):
                       txt = run(ctx_ids, tail, b, policy)
                       f.write(json.dumps({"mode": a.mode, "ctx": a.ctx, "depth": depth, "trial": t,
                                           "policy": policy, "budget": b, "ok": key in txt}) + "\n")
                       if policy == "full": break
   ```

   The filler is repeated 1,000 times (about 20,000 tokens), so contexts up to about 16K tokens work. On Apple Silicon, change the device line to <code>dev = "mps" if torch.backends.mps.is_available() else "cpu"</code> and keep float32.

   <div class="expect">The file exists. Read the walk-through in the worked solution if any function is unclear before you run it.</div>

3. Write your prediction for the window and sink policies in <code>notes/w22.md</code> now. Use only geometry: the needle sits at about 10%, 50% or 90% of the 4,096 tokens; a window of B tokens keeps the last B positions. Which (depth, budget) pairs can possibly succeed?

   <div class="expect">A small table of depth by budget with "can succeed" or "cannot" in each cell.</div>

4. Smoke-test with the full cache: one trial, one depth. This checks the model, the tokenizer and the generation loop before you spend an hour.

   ```bash
   python3 bench/longctx/evict.py --mode q-in-prompt --policies full --depths 0.5 --trials 1 --out results/w22/smoke.jsonl
   cat results/w22/smoke.jsonl
   ```

   <div class="expect">One line with "policy": "full" and "ok": true. If ok is false with the full cache, stop and fix the setup (see Common mistakes); no eviction result means anything until the full cache passes.</div>

5. Run the q-in-prompt experiment. GPU, default settings:

   ```bash
   python3 bench/longctx/evict.py --mode q-in-prompt --ctx 4096
   ```

   CPU path, with budgets at the same fractions of the context (1/16, 1/8, 1/4):

   ```bash
   python3 bench/longctx/evict.py --mode q-in-prompt --ctx 2048 --budgets 128,256,512 --trials 3
   ```

   <div class="expect">results/w22/evict.jsonl grows by 10 lines per trial and depth (one full-cache line plus three budgets for each of three policies): 300 lines with the defaults, 90 on the CPU path.</div>

6. Summarise accuracy by policy and budget.

   ```bash
   python3 -c "import pandas as pd; d=pd.read_json('results/w22/evict.jsonl', lines=True); print(d[d['mode']=='q-in-prompt'].groupby(['policy','budget'])['ok'].mean().unstack())"
   ```

   <div class="expect">A table with one row per policy and one column per budget (the full policy appears only in the first budget column). Copy it into your notes next to your prediction.</div>

## Check your result

- **The full cache must score near 100%.** It is the ceiling; everything else is measured against it.
- **Window and sink must score exactly zero wherever the needle lies outside the kept window**, at every budget, because the key's tokens are masked. Any success there means the mask is not applied.
- **Window and sink should be nearly identical.** Sinks keep the model fluent; they do not bring back a needle outside the window.
- **Accuracy should not fall as the budget grows**, for any policy, beyond trial-to-trial noise.
- **The SnapKV-style policy should beat window and sink** in this mode, because the observation window contains the question, which attends to the needle.

## Worked solution

**1. The code, function by function.**

1. **Argument parsing and the model.** Defaults give 4,096-token contexts, budgets of 256, 512 and 1,024 tokens, three depths and ten trials. The model loads with <code>attn_implementation="eager"</code>, the only implementation that returns attention weights.
2. **<code>make</code>** builds one test document: a random slice of filler, with the needle (the key, stated twice) inserted at the chosen depth. Lengths are chosen so that document plus question is exactly <code>ctx</code> tokens.
3. **<code>keep_set</code>** turns a policy and a budget into a 0/1 mask over the n cached positions. Window keeps the last B positions. Sink keeps 4 sink positions plus the last B − 4. Snap smooths the scores with a width-7 max-pool (so neighbours of a high-scoring token are kept), forces the observation window in, and keeps the top B.
4. **<code>run</code>, prefill.** It prefills all but the last <code>obs</code> tokens with full attention, then the last <code>obs</code> tokens with <code>output_attentions=True</code>. The score of position j is the attention it receives from the observation window, summed over all layers, heads and window queries.
5. **<code>run</code>, decode.** It feeds the tail (the last question token, or the whole question in the other mode), then keeps generating greedily, 8 new tokens in all. At every step the attention mask is the eviction mask for the first n positions and ones for everything added after compression. Positions are passed explicitly so that rotary embeddings see the true positions.
6. **The main loop** writes one JSON line per (depth, trial, policy, budget) with <code>"ok": key in txt</code>. The full policy runs once per trial, not once per budget.

**2. The prediction from geometry (derived, not measured).** With <code>ctx</code> = 4,096, the needle starts at about 405, 2,027 and 3,648 for depths 0.1, 0.5 and 0.9 (taking the needle as about 26 tokens and the question as about 16, which is approximate). The window keeps positions from n − B onward, with n = 4,095 in this mode:

| Needle depth | B = 256 (keeps from 3,839) | B = 512 (from 3,583) | B = 1,024 (from 3,071) |
|---|---|---|---|
| 0.1 (about 405) | cannot | cannot | cannot |
| 0.5 (about 2,027) | cannot | cannot | cannot |
| 0.9 (about 3,648) | cannot | can | can |

Averaged over depths, the window and sink rows can reach at most **0, 1/3 and 1/3** for budgets 256, 512 and 1,024. The CPU path (2,048 tokens, budgets 128, 256 and 512) gives the same pattern, with the 0.9 needle only about 14 tokens inside the window at B = 256, so a small tokenizer difference can flip that cell.

**3. Reading your table.** Expect the full cache near 1.0 and window and sink at or below the geometric ceiling above.

For the SnapKV-style policy, expect accuracy near the full cache at all three budgets: the observation window holds the question's words "pass key", which attend strongly to the needle's identical words, so the needle's tokens score high and survive. That is the setting in which query-aware eviction looks nearly lossless, and the setting in which most papers report it. If the snap row is low here, look for a bug (for example, scores taken from the wrong layer range) before you go on.

**4. The answer to the question.** In q-in-prompt mode accuracy depends on whether the policy can see the question: position-based policies follow the geometric ceiling exactly, and the SnapKV-style policy keeps the needle at budgets of 1/16 of the context or more. Lab 22.4 asks whether that advantage survives when the question arrives after compression.

## Common mistakes

- **Full cache fails.** Usually the wrong dtype on a device that does not support it, or a model other than the instruct model. Run the smoke test on CPU in float32 to separate setup problems from eviction effects.
- **Using SDPA or FlashAttention.** They do not return attention weights, so <code>o2.attentions</code> is empty or None. Keep <code>attn_implementation="eager"</code>.
- **Appending to an old results file.** The script opens its output in append mode. Delete or rename <code>results/w22/evict.jsonl</code> before a clean rerun, or you will average old and new runs.
- **Contexts longer than the filler.** If you raise <code>--ctx</code> far beyond 16K, <code>make</code> fails because the filler is too short; increase the repeat count.
- **Looking at the results before writing the prediction.** The point of step 3 is to test your model of the policies; write it first.
