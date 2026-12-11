---
course: "ml-systems"
week: 19
kind: "lab"
order: 2
title: "Build an iteration-level scheduler simulator"
minutes: 25
summary: "Write a trace-driven simulator of a continuous-batching engine, with chunked prefill, recompute preemption and two policies, and prove it correct on a case you can compute by hand."
covers:
  - "Turning the step-time model into an event loop of engine steps"
  - "Admission, preemption by recompute and a decode-first token budget in code"
  - "Validating a simulator against hand calculations and invariants"
needs:
  - "Any machine with Python 3.10+ and pandas (CPU only)"
  - "Lab 19.1's trace and calibration.json"
  - "About 60 minutes"
chapters:
  - { t: "0:00", title: "The task: an engine you can run on a laptop" }
  - { t: "2:00", title: "The design: one loop iteration is one engine step" }
  - { t: "5:30", title: "Walking through the code, block by block" }
  - { t: "13:00", title: "A two-request test you can compute by hand" }
  - { t: "18:30", title: "Invariants on a full trace" }
  - { t: "22:30", title: "Common mistakes" }
---

## The problem

Comparing scheduling policies on a real engine takes a GPU, hours of runs and care to change one thing at a time. A **simulator** lets you compare them in seconds on any machine, and, just as important, it forces you to write down exactly what you believe the engine does. This problem builds one.

The simulator replays a trace through a model of a continuous-batching engine ([Lesson 19.2](../l02-continuous-batching/)) whose step time follows the step-time model of [Lesson 19.3](../l03-chunked-prefill/), including the KV-read term we left out there. Each loop iteration is one engine step: admit, preempt by recompute when the KV cache overflows ([Lesson 19.6](../l06-preemption-recompute-swap/)), build the step under a token budget with decodes first ([Lesson 19.4](../l04-vllm-v1-scheduler/)), advance time, and retire finished requests.

It supports three policies:

| Policy | Prefill | Queue order |
|---|---|---|
| `nochunk` | whole prompts in one step; decodes stall during that step | FCFS |
| `chunked` | chunks under the token budget, decodes first | FCFS |
| `priority` | as `chunked` | interactive (class 0) before batch (class 1), then arrival |

**Deliverables.** `bench/sched_sim.py`, `analysis/check_sim.py`, the per-request dumps of the two-request test in `results/w19/`, and in `notes/w19.md` a table of your hand predictions next to the simulator's numbers for that test.

**Question to answer.** Does your simulator reproduce, to within a millisecond, the TTFT and inter-token gaps you can compute by hand for a two-request case, with and without chunking?

## Before you start

Finish [Lab 19.1](../lab01-calibrate-and-trace/): you need a trace in `traces/` (the Azure trace or `traces/synth.csv`) and the flags line from `results/w19/calibration.json`. The simulator's defaults are the entry-tier estimates for an 8B model at 4.9 bits, so you can run everything here before plugging in your own numbers.

```bash
cd mlsys-testbed && . .venv/bin/activate
ls traces/ results/w19/calibration.json
```

## Steps

1. Read the design before the code. Each request is a dictionary with its arrival time `arr`, `prompt` and `out` lengths, class `cls` (0 interactive, 1 batch) and state: `pf` (prompt tokens processed so far), `gen` (output tokens generated), `kv` (KV tokens held), `first` (time of first token), `last` (time of the latest token), `gap` (largest gap between tokens) and `pre` (number of preemptions). A request is **prefilling** while `pf < prompt` and **decoding** once `pf == prompt`. A preempted request goes back to the queue with its generated tokens appended to its prompt, which is exactly how recomputation works.

   <div class="expect">You can say in one sentence what each of the eight numbered blocks in the next step's code does before you read it.</div>

2. Write `bench/sched_sim.py`. The loading function rescales the trace's inter-arrival times so that the mean rate equals the requested rate while keeping the burst shape, clips lengths, and marks a fraction of requests as batch class with a fixed seed. Batch requests get a TTFT target ten times looser than interactive ones.

   ```python
   # bench/sched_sim.py : trace-driven iteration-level scheduler simulator (times in seconds)
   import argparse, json, random
   import pandas as pd


   def load(a, rate):
       df = pd.read_csv(a.trace).head(a.n)
       t = pd.to_datetime(df.TIMESTAMP)
       t = (t - t.iloc[0]).dt.total_seconds()
       k, rng = len(df) / rate / t.iloc[-1], random.Random(0)   # keep the burst shape, set the mean rate
       return [dict(arr=x * k, prompt=int(min(max(p, 1), a.max_in)), out=int(max(min(o, a.max_out), 1)),
                    cls=int(rng.random() < a.batch_frac))
               for x, p, o in zip(t, df.ContextTokens, df.GeneratedTokens)]


   def step_time(a, n_tok, kv_read):
       # c + max(weights/BW plus KV reads, tokens/prefill rate)
       mem = a.tg_ms / 1000 * (1 + kv_read * a.kv_bytes / a.w_bytes)
       return a.c_ms / 1000 + max(mem, n_tok / a.pp_tps)


   def simulate(reqs, a):
       if a.policy == "priority":
           key = lambda r: (r["cls"], r["arr"])          # interactive (0) before batch (1), then arrival
       else:
           key = lambda r: r["arr"]                      # FCFS
       arr = sorted(reqs, key=lambda r: r["arr"])
       wait, run, done, now, kv, i = [], [], [], 0.0, 0, 0
       for r in reqs:
           r.update(prompt0=r["prompt"], out0=r["out"], pf=0, gen=0, kv=0, first=None, last=0, gap=0, pre=0)
       while i < len(arr) or wait or run:
           # 1. arrivals up to now join the waiting queue
           while i < len(arr) and arr[i]["arr"] <= now:
               wait.append(arr[i]); i += 1
           if not wait and not run:
               now = arr[i]["arr"]; continue
           dec = lambda: [r for r in run if r["pf"] == r["prompt"]]
           # 2. not enough KV for this step's decode tokens: preempt by recompute
           while dec() and kv + len(dec()) > a.kv_tokens:
               v = max(run, key=key); run.remove(v); kv -= v["kv"]; v["pre"] += 1
               v.update(prompt=v["prompt"] + v["gen"], out=v["out"] - v["gen"], gen=0, pf=0, kv=0)
               wait.append(v)
           # 3. admit waiting requests in policy order while the whole prompt fits
           wait.sort(key=key)
           for r in list(wait):
               if kv + r["prompt"] > a.kv_tokens * 0.95:
                   break
               wait.remove(r); run.append(r); r["kv"] = r["prompt"]; kv += r["prompt"]
           # 4. build the step: every decode, then prefill chunks in policy order under the token budget
           d, chunks = dec(), []
           budget = 10**9 if a.policy == "nochunk" else a.budget - len(d)
           for r in sorted([r for r in run if r["pf"] < r["prompt"]], key=key):
               need = r["prompt"] - r["pf"]
               if a.policy == "nochunk":
                   c = need                              # the whole prompt in one step
               else:
                   if budget <= 0:
                       break
                   c = min(budget, need)
               chunks.append((r, c)); budget -= c
           if a.policy == "nochunk" and chunks:
               d = []                                    # decodes stall while a prompt runs
           # 5. advance time by the step-time model
           now += step_time(a, sum(c for _, c in chunks) + len(d), sum(r["kv"] for r in d))
           # 6. a finished prefill emits a token (the first one, or the first after a preemption)
           for r, c in chunks:
               r["pf"] += c
               if r["pf"] == r["prompt"]:
                   if r["first"] is None:
                       r["first"] = now
                   else:
                       r["gap"] = max(r["gap"], now - r["last"])   # the stall caused by the preemption
                   r["gen"], r["last"], r["kv"] = 1, now, r["kv"] + 1; kv += 1
           # 7. every decode emits one token
           for r in d:
               r["gen"] += 1; r["kv"] += 1; kv += 1
               r["gap"] = max(r["gap"], now - r["last"]); r["last"] = now
           # 8. retire finished requests and free their KV
           for r in [r for r in run if r["pf"] == r["prompt"] and r["gen"] >= r["out"]]:
               run.remove(r); kv -= r["kv"]; r["fin"] = now; done.append(r)
       df = pd.DataFrame([dict(arr=r["arr"], cls=r["cls"], prompt=r["prompt0"], out=r["out0"], pre=r["pre"],
                               gap=r["gap"], ttft=r["first"] - r["arr"], e2e=r["fin"] - r["arr"],
                               tpot=(r["fin"] - r["first"]) / max(r["out0"] - 1, 1)) for r in done])
       df["good"] = (df.ttft <= df.cls.map({0: a.ttft_slo, 1: 10 * a.ttft_slo})) & (df.tpot <= a.tpot_slo)
       return df


   def summary(df, a, rate):
       q = lambda c, x: round(float(df[c].quantile(x)), 3)
       return dict(rate=rate, policy=a.policy, budget=a.budget, attain=round(float(df.good.mean()), 3),
                   attain_interactive=round(float(df[df.cls == 0].good.mean()), 3),
                   ttft_p50=q("ttft", .5), ttft_p99=q("ttft", .99), tpot_p99=q("tpot", .99),
                   gap_p99=q("gap", .99), preemptions=int(df.pre.sum()))


   p = argparse.ArgumentParser()
   p.add_argument("trace")
   p.add_argument("--policy", choices=["nochunk", "chunked", "priority"], default="chunked")
   p.add_argument("--dump", default="")                  # if set, write per-request CSVs with this prefix
   for k, v in dict(rates="0.1,0.2,0.3,0.4,0.5,0.6,0.8,1.0", n=800, max_in=4000, max_out=500, batch_frac=0.3,
                    pp_tps=1400.0, tg_ms=18.0, c_ms=2.0, w_bytes=4.9e9, kv_bytes=131072.0,
                    kv_tokens=16000, budget=128, ttft_slo=4.0, tpot_slo=0.1).items():
       p.add_argument("--" + k.replace("_", "-"), type=type(v), default=v)
   a = p.parse_args()
   for rate in map(float, a.rates.split(",")):
       df = simulate(load(a, rate), a)
       if a.dump:
           df.to_csv(f"{a.dump}_{a.policy}_r{rate}.csv", index=False)
       print(json.dumps(summary(df, a, rate)), flush=True)
   ```

   <div class="expect">python bench/sched_sim.py --help lists the trace argument, --policy, --dump and the fourteen numeric options with their defaults.</div>

3. Make a two-request trace you can compute by hand. Request A arrives at 0 s with a 280-token prompt and 200 output tokens. Request B arrives at 1 s with a 3,000-token prompt and 2 output tokens. With two requests 1 s apart and `--rates 2`, the rescaling factor is 2 / 2 / 1 = 1, so the times stay as written. `--batch-frac 0` makes both interactive.

   ```bash
   printf 'TIMESTAMP,ContextTokens,GeneratedTokens\n2023-11-16 18:00:00.000000,280,200\n2023-11-16 18:00:01.000000,3000,2\n' > traces/tiny.csv
   ```

   Before running, predict with the defaults (c = 2 ms, 18 ms of weight streaming, 1,400 prompt tokens/s, budget 128):

   | Quantity | No chunking | Chunked, budget 128 |
   |---|---|---|
   | A's TTFT | 2 + 280/1.4 = 202.0 ms | two 128-token steps at 2 + 91.4 = 93.4 ms, then 24 tokens at 2 + 18 = 20 ms: 206.9 ms |
   | B's TTFT | about one step of 2 + 3,000/1.4 = 2,145 ms, plus up to one decode step of waiting | 24 steps of (127 prompt + 1 decode) tokens, about 2.2 s |
   | A's largest gap | the 2,145 ms prompt step plus one decode step of about 20 ms: about 2.17 s | one mixed step of 128 tokens: 93.4 ms |

   <div class="expect">A table like this one in notes/w19.md, written before you run the simulator.</div>

4. Run both policies on the tiny trace with per-request dumps and compare with your predictions.

   ```bash
   for pol in nochunk chunked; do
     python bench/sched_sim.py traces/tiny.csv --policy $pol --rates 2 --batch-frac 0 --dump results/w19/tiny
   done
   python -c "
   import pandas as pd
   for p in ['nochunk', 'chunked']:
       print(p); print(pd.read_csv(f'results/w19/tiny_{p}_r2.0.csv')[['arr','prompt','out','ttft','tpot','gap']].round(4).to_string(index=False))"
   ```

   <div class="expect">For each policy, two rows (B first, because it finishes first). A's TTFT and gap match the predictions to within a millisecond; B's TTFT is within one decode step (about 20 ms) of the prediction.</div>

5. Write invariant checks and run them on a full trace. A simulator can pass one hand-made case and still be wrong on real traffic, so check properties that must hold for every request.

   ```python
   # analysis/check_sim.py : invariants every per-request dump from sched_sim.py must satisfy
   import sys
   import pandas as pd

   path, pp_tps, floor_ms = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])   # floor = c_ms + tg_ms
   df = pd.read_csv(path)
   checks = {
       "TTFT >= prompt / pp_tps (no prompt is faster than pure prefill)":
           (df.ttft >= df.prompt.clip(upper=4000) / pp_tps - 1e-9).all(),
       "TPOT >= one decode step (c + tg)":
           (df[df.out > 1].tpot >= floor_ms / 1000 * 0.999).all(),
       "max gap >= TPOT (the worst gap is at least the average gap)":
           (df[df.out > 1].gap >= df[df.out > 1].tpot * 0.999).all(),
       "end-to-end >= TTFT": (df.e2e >= df.ttft).all(),
   }
   for name, ok in checks.items():
       print(("PASS " if ok else "FAIL ") + name)
   print(f"{len(df)} requests, {int(df.pre.sum())} preemptions, attainment {df.good.mean():.3f}")
   ```

   ```bash
   T=traces/synth.csv     # or traces/azure_conv_2023.csv
   python bench/sched_sim.py $T --rates 0.4 --dump results/w19/check
   python analysis/check_sim.py results/w19/check_chunked_r0.4.csv 1400 20
   python bench/sched_sim.py $T --rates 0.8 --policy nochunk --dump results/w19/check
   python analysis/check_sim.py results/w19/check_nochunk_r0.8.csv 1400 20
   ```

   <div class="expect">Four PASS lines for each run, and a final line with 800 requests. The second argument is your pp_tps and the third is c_ms + tg_ms; use your own calibration if you changed the defaults.</div>

## Check your result

- In the two-request test, A's TTFT is 202.0 ms without chunking and 206.9 ms with it: chunking costs A almost nothing, because A's prompt is short.
- A's largest gap drops by a factor of about 23 when chunking is on (about 2.17 s to 93.4 ms). That ratio is the whole case for chunked prefill.
- B's TTFT is slightly longer with chunking (about 2.22 s against 2.15 s), because 24 steps each pay the 2 ms overhead and carry A's decode token.
- Every invariant passes on a full trace at a low and a high rate, for both `chunked` and `nochunk`.
- One run of 800 requests at one rate takes about a second; if it takes minutes, you have an accidental quadratic loop (see Common mistakes).

## Worked solution

The complete code is `bench/sched_sim.py` from Step 2 and `analysis/check_sim.py` from Step 5. The full command sequence is Steps 3 to 5.

**Actual output of Step 4** (input: the two-request `traces/tiny.csv` above with the simulator's default entry-tier parameters):

```text
nochunk
 arr  prompt  out   ttft   tpot    gap
 1.0    3000    2 2.1526 0.0216 0.0216
 0.0     280  200 0.2020 0.0310 2.1665
chunked
 arr  prompt  out   ttft   tpot    gap
 1.0    3000    2 2.2206 0.0216 0.0216
 0.0     280  200 0.2069 0.0289 0.0934
```

**Actual output of Step 5** (input: `traces/synth.csv` from Lab 19.1 with default parameters): every check printed PASS; the chunked run at 0.4 requests/s reported 800 requests, 0 preemptions and attainment 0.894, and the no-chunking run at 0.8 requests/s reported 800 requests, 1 preemption and attainment 0.128.

**Walk-through of the key parts.**

1. **Rescaling (`load`).** Multiplying every arrival time by k = n / rate / span sets the mean rate while keeping bursts bursty. Using a real trace's shape matters: Lab 19.1 found a CV of 1.41 in the synthetic trace, and bursts move the knee.
2. **Preemption (block 2).** Before building a step, the simulator checks that every decoding request can add one KV token. If not, it removes the request with the largest policy key (the latest arrival under FCFS, the latest batch request under priority), frees its KV, and requeues it with its generated tokens folded into its prompt. This is vLLM's recompute preemption.
3. **Admission (block 3).** A waiting request is admitted only if its whole prompt fits under 95 percent of the KV budget, like vLLM's full-input reservation with a 5 percent watermark. The queue is sorted by the policy key, and admission stops at the first request that does not fit (no skipping ahead).
4. **The step (blocks 4 and 5).** Decodes go in first and each takes one token of the budget; prefill chunks fill the rest, in policy order. Step time uses the number of tokens and the KV read by decoding requests. Under `nochunk`, whole prompts go in and decodes are dropped from that step, which models the stall.
5. **Emitting tokens (blocks 6 and 7).** A request whose prompt completes emits a token in that step. If it had a first token before (it was preempted), the time since its last token counts as a gap, so preemption stalls show up in the gap metric.
6. **Metrics.** TTFT is first token minus arrival, TPOT is (finish − first) / (output − 1), and a request is good if both meet their targets.

**Answer to the question.** Yes. A's TTFT (202.0 and 206.9 ms) and A's largest gap (2.1665 s and 93.4 ms) match the hand predictions to within 0.1 ms. B's TTFT (2.1526 and 2.2206 s) is within one decode step of the prediction: B arrived 1 s in, in the middle of one of A's 20 ms decode steps, and had to wait for that step to end before its prefill could start.

**How we changed the old lab's code, and why.** Three changes, each a modelling decision you should know about:

1. **A preemption's stall now counts as a gap.** The original version reset a resumed request's last-token time without recording the stall, so preempted requests looked smooth. Block 6 now records it.
2. **Prefill chunks follow the policy order.** The original filled chunks in admission order, so `priority` only mattered when the KV cache was full, which it rarely is. vLLM applies priority to the waiting queue, where requests wait for budget; sorting the chunk candidates by the policy key is the closer model.
3. **Defaults.** The budget default is 128 (from the TPOT rule in Lab 19.1, since 256 tokens make 185 ms steps that break a 100 ms TPOT target on the entry tier) and the interactive TTFT target is 4 s (a 4,000-token prompt alone needs 2.9 s of prefill on the entry tier, so a 2 s target is infeasible for the longest prompts whatever the policy).

## Common mistakes

- **Removing items from a list while looping over that same list.** Python then skips elements. Loop over a copy (`for r in list(wait)`), as the code does.
- **Forgetting that a trace with one request, or two requests at the same timestamp, has a span of zero.** The rescaling divides by the span. Give tiny traces distinct timestamps.
- **Counting the decode tokens outside the budget.** Each decode takes one token of the budget (`a.budget - len(d)`). If you forget this, steps grow beyond the budget and the TPOT rule stops holding.
- **Admitting a prompt larger than the KV budget.** It can never fit, so the loop admits nothing and spins forever. Keep `--max-in` well below `--kv-tokens`.
- **Changing defaults between runs without noting it.** Put the full command line of every run in `notes/w19.md`; one changed default silently invalidates a comparison.
