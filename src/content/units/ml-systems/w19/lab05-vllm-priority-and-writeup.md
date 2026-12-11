---
course: "ml-systems"
week: 19
kind: "lab"
order: 5
title: "Priority scheduling in vLLM, and the write-up"
minutes: 25
summary: "Switch vLLM to its priority policy with a 70/30 mix of interactive and batch requests, measure who gains and who pays, and write up which simulator predictions held and why the others did not."
covers:
  - "Running vLLM's priority policy with per-request priorities"
  - "Reading per-class TTFT and TPOT under FCFS and priority"
  - "Explaining each simulator-engine disagreement by a named simplification"
  - "The week's lab report"
needs:
  - "GPU path: the entry-tier GPU and vLLM environment of Lab 19.4"
  - "CPU path: no engine run (llama-server has no priority policy); use the simulator and your Lab 19.4 llama-server data"
  - "Labs 19.1 to 19.4 results"
  - "About 75 minutes"
chapters:
  - { t: "0:00", title: "The task: who gains and who pays under priority" }
  - { t: "2:00", title: "Starting vLLM with the priority policy" }
  - { t: "5:00", title: "Four rates with a 70/30 class mix" }
  - { t: "9:30", title: "Per-class tables: FCFS against priority" }
  - { t: "13:30", title: "What the simulator predicted" }
  - { t: "17:30", title: "Writing up agreements and disagreements" }
  - { t: "22:30", title: "Common mistakes" }
---

## The problem

[Lesson 19.7](../l07-scheduling-policies/) said that static priority protects interactive traffic and starves low classes under sustained load. [Lab 19.3](../lab03-simulate-policies/) showed it in simulation. Now measure it in a real engine: vLLM's `priority` policy ([Lesson 19.4](../l04-vllm-v1-scheduler/)), with 70 percent of requests sent at priority 0 (interactive) and 30 percent at priority 1 (batch; lower values are served first).

Then close the week's lab with the write-up: for every metric you measured in Labs 19.4 and 19.5, did the simulator predict the direction of the change, and where it did not, which simplification of the simulator explains it?

**This problem needs the GPU path of Lab 19.4.** On the CPU path, llama-server has no priority policy: skip Steps 1 to 3, run Step 4 (the simulator), and write the report (Step 5) about the token-budget comparison of Lab 19.4 only.

**Deliverables.** `results/w19/vllm_prio_r*.jsonl` with metrics samples and server log, the updated `results/w19/vllm_table.csv`, `results/w19/pred_prio.jsonl`, and in `notes/w19.md` the final report: (e) how TTFT and TPOT moved for each class when you cut the budget and when you switched to priority, next to the simulator's prediction, and a list of disagreements, each explained by a named simplification.

**Question to answer.** Under priority scheduling, how much TTFT do interactive requests gain and how much do batch requests lose, at each load, and did the simulator get the direction and rough size right?

## Before you start

You need the Lab 19.4 files `results/w19/vllm_b2048_r*.jsonl` (the FCFS baseline; its requests carry the same class labels and the same arrival times, because the client uses the same seed) and the vLLM environment.

```bash
cd mlsys-testbed && . .venv-vllm/bin/activate
ls results/w19/vllm_b2048_r*.jsonl
nvidia-smi --query-gpu=name,memory.used --format=csv
```

## Steps

1. Start vLLM with the priority policy. Keep every other flag as in the Lab 19.4 baseline (budget 2,048, prefix caching off), so that the policy is the only change. Then send one request with priority 1 by hand to check that the server accepts the field (a server running FCFS rejects any priority other than 0).

   ```bash
   M=Qwen/Qwen2.5-1.5B-Instruct
   vllm serve $M --max-model-len 4096 --no-enable-prefix-caching --max-num-batched-tokens 2048 \
     --scheduling-policy priority --port 8000 > results/w19/vllm_prio.log 2>&1 & S=$!
   until curl -sf localhost:8000/health > /dev/null; do sleep 2; done
   curl -s localhost:8000/v1/completions -H 'Content-Type: application/json' \
     -d "{\"model\": \"$M\", \"prompt\": \"Hello\", \"max_tokens\": 8, \"priority\": 1}" | head -c 300; echo
   ```

   <div class="expect">A JSON completion with a choices list. An error that mentions priority means the policy flag did not take effect: check the log and vllm serve --help.</div>

2. Warm up and run the four rates with the class labels sent as priorities. Only the policy differs from the Lab 19.4 baseline: same prompts, same arrival times, same labels.

   ```bash
   python bench/openloop.py --rate 1 --n 8 --output-len 16 --send-priority --out /tmp/warmup.jsonl
   TAG=prio
   for r in 2 4 8 16; do
     ( while sleep 0.5; do curl -s localhost:8000/metrics | grep -E "num_requests_(running|waiting)|preempt" \
         | sed "s/^/$(date +%s.%N) /"; done ) > results/w19/vllm_${TAG}_r$r.metrics & P=$!
     python bench/openloop.py --rate $r --send-priority --out results/w19/vllm_${TAG}_r$r.jsonl
     kill $P
   done
   kill $S; wait $S
   ```

   <div class="expect">Four pairs of summary lines. At 2 requests/s the two classes look alike. At 8 and 16 requests/s, class 0 TTFT is much lower than class 1 TTFT, and both differ from the FCFS baseline at the same rate.</div>

3. Rebuild the table, now with the FCFS baseline (`b2048`), the smaller budget (`b512`) and the priority runs (`prio`), and pull out the per-class rows you need.

   ```bash
   . .venv/bin/activate
   python analysis/serve_table.py results/w19/vllm > /dev/null
   python -c "
   import pandas as pd
   t = pd.read_csv('results/w19/vllm_table.csv')
   t = t[t.run.isin(['b2048', 'prio']) & (t.prio != 'all')]
   print(t.pivot_table(index=['rate', 'prio'], columns='run', values=['ttft_p50', 'ttft_p99', 'tpot_p50_ms']).round(3))"
   ```

   <div class="expect">A table with one row per rate and class and columns for b2048 (FCFS) and prio. At the overloaded rates, class 0 TTFT is lower under prio and class 1 TTFT is higher.</div>

4. Get the simulator's prediction with the same inputs as Lab 19.4, Step 6, for the chunked (FCFS) and priority policies, with per-request dumps so that you can split by class.

   ```bash
   V="--n 400 --rates 2,4,8,16 --pp-tps 7500 --tg-ms 11.4 --w-bytes 3.1e9 --kv-bytes 28672 --kv-tokens 100000"
   for pol in chunked priority; do
     python bench/sched_sim.py traces/rand1024.csv $V --budget 2048 --policy $pol --dump results/w19/predprio
   done | tee results/w19/pred_prio.jsonl
   python -c "
   import pandas as pd
   for r in [2, 4, 8, 16]:
       for p in ['chunked', 'priority']:
           g = pd.read_csv(f'results/w19/predprio_{p}_r{r}.0.csv').groupby('cls')
           print(r, p, 'TTFT p50', g.ttft.median().round(2).to_dict(), 'p99', g.ttft.quantile(.99).round(2).to_dict(),
                 'TPOT p50 ms', (g.tpot.median() * 1000).round(0).to_dict())"
   ```

   <div class="expect">Eight lines, one per rate and policy, each with TTFT and TPOT for class 0 and class 1.</div>

5. Write the report in `notes/w19.md`. Use this structure, and fill every bracket from your files.

   ```markdown
   ## Lab 19.5 report: simulator against vLLM

   Setup: [GPU, vLLM version, model], prefix caching off, 400 requests per run, 1,024 in / 256 out,
   Poisson arrivals at 2, 4, 8, 16 req/s. Environment: results/w19/env_vllm.txt.

   ### (e) What moved
   | Change | Metric | Rate | Measured before -> after | Simulator before -> after | Direction held? |
   |---|---|---|---|---|---|
   | budget 2048 -> 512 | gap p99 | 4 | ... | 275 -> 70 ms | ... |
   | budget 2048 -> 512 | TTFT p50 | 4 | ... | 0.200 -> 0.255 s | ... |
   | FCFS -> priority | class 0 TTFT p50 | 8 | ... | 15.6 -> 6.5 s | ... |
   | FCFS -> priority | class 1 TTFT p50 | 8 | ... | 15.7 -> 41.6 s | ... |

   ### Disagreements and their named causes
   1. [metric, size of the disagreement] -> [simplification: attention cost / CUDA graphs /
      sampling and CPU overhead / admission rule / request cap / ...] because [one sentence].
   ```

   <div class="expect">A filled table with at least the four rows above (add rows for every rate you consider informative) and one numbered line per disagreement.</div>

## Check your result

- At 2 requests/s (below the ceiling), FCFS and priority should give nearly identical numbers for both classes: with no queue, there is nobody to reorder.
- At 8 and 16 requests/s, class 0 TTFT under priority must be lower than under FCFS, and class 1 TTFT higher. If both classes look alike, the priority field did not reach the scheduler (check Step 1).
- Averaged over both classes, priority should not be much faster than FCFS: priority moves waiting time between classes, it does not create capacity.
- Preemption counts should be similar under both policies at the same rate, because the KV pressure is the same; what changes is who gets preempted (under priority, batch requests first).
- Every disagreement in your report names one concrete simplification of the simulator. "The simulator is not accurate" is not an explanation.

## Worked solution

The complete code is the commands of Steps 1 to 4 (they reuse `bench/openloop.py`, `analysis/serve_table.py` and `bench/sched_sim.py` from earlier problems) and the report template of Step 5. **We could not run vLLM on a GPU for this course page.** Below are the simulator's predictions (actual simulator output for the inputs of Step 4, which assume 100,000 KV tokens) and a model report showing how to explain each kind of outcome. The vLLM side is derived from the lessons, not measured.

**Predicted (simulated) TTFT p50 by class, budget 2,048.**

| Rate (req/s) | FCFS class 0 | FCFS class 1 | Priority class 0 | Priority class 1 |
|---|---|---|---|---|
| 2 | 0.15 s | 0.15 s | 0.15 s | 0.15 s |
| 4 | 0.20 s | 0.21 s | 0.20 s | 0.21 s |
| 8 | 15.6 s | 15.7 s | 6.5 s | 41.6 s |
| 16 | 27.9 s | 29.6 s | 15.9 s | 57.4 s |

At 4 requests/s the medians do not move, but the tails do: p99 TTFT went from 0.79 to 0.69 s for class 0 and from 0.81 to 1.16 s for class 1. Predicted TPOT p50 at 8 requests/s was 61 ms for both classes under FCFS, and 66 ms (class 0) and 48 ms (class 1) under priority.

**Reading the prediction.**

1. **Below the ceiling, priority does almost nothing.** At 2 and 4 requests/s the queue is usually empty, so order rarely matters; only the tail shifts.
2. **Above the ceiling, priority moves the queue from one class to the other.** At 8 requests/s, class 0's median TTFT falls by a factor of about 2.4 (15.6 to 6.5 s) and class 1's rises by a factor of about 2.7 (15.7 to 41.6 s). Class 0 still misses any interactive SLO, because 8 requests/s is above the ceiling of about 5.9 for all traffic: protecting a class requires that the protected class alone fits.
3. **TPOT shifts the other way.** Under priority, interactive prefills are always in the step, so interactive decodes share steps with prefill chunks more often (higher TPOT); batch requests, once they finally run, often decode while fewer prompts compete (lower TPOT).

**Model report: likely disagreements and how to explain them.**

1. **Measured gaps and TPOT are larger than predicted at every rate.** Simplification: the step-time model ignores attention cost beyond KV reads, sampling, detokenisation and the scheduler's CPU time. Estimate the missing per-step cost from the 2 requests/s run and add it to `--c-ms`.
2. **Measured TTFT rises more than predicted when the budget drops to 512.** Simplification: a constant c per step. Mixed steps may run outside the captured CUDA graphs ([Week 18](../../w18/)), so a step with a prefill chunk costs more fixed time than a pure decode step.
3. **The knee appears at a different rate than 5.9 requests/s.** Simplification: R_prefill was estimated from half of peak FLOPs, not measured for this model and engine. Replace 7,500 with the prefill rate implied by your measured low-load TTFT and rerun Step 4.
4. **Priority helps class 0 less in vLLM than in the simulator.** Simplification: the simulator orders all prefill chunks by priority every step, while vLLM serves **running** requests first and applies priority to the waiting queue and to preemption victims ([Lesson 19.4](../l04-vllm-v1-scheduler/)). A batch request already in its chunked prefill keeps its place.
5. **Fewer preemptions in vLLM than in the simulator.** Simplification: the admission rule. vLLM also caps running requests (`max_num_seqs`) and keeps a watermark; the simulator admits until 95 percent of the KV budget is reserved.

**Answer to the question (the form your answer should take).** "Below the ceiling (2 and 4 requests/s) priority changed medians by less than [x] percent for both classes, as predicted. At 8 requests/s it cut class 0 TTFT p50 from [a] to [b] s and raised class 1's from [c] to [d] s; the simulator predicted 15.6 to 6.5 s and 15.7 to 41.6 s. The direction held; the size differed by [factor], explained by [simplification 4]."

## Common mistakes

- **Comparing priority runs with a baseline that used different prompts or arrivals.** Keep `--seed`, `--n`, `--input-len` and `--output-len` identical to Lab 19.4; only `--send-priority` and the server policy change.
- **Sending priorities to an FCFS server.** vLLM rejects non-zero priorities unless the priority policy is on; those requests show up as errors, not as slow requests. Check the `ok` count.
- **Judging the policy by the overall average.** Priority shifts latency between classes; always report both classes, and their tails.
- **Claiming protection that capacity cannot deliver.** If the interactive class alone exceeds the server's ceiling, no ordering policy can meet its SLO. Admission control or more capacity is the fix ([Lesson 19.8](../l08-goodput-and-queueing/)).
- **Stopping at "the simulator was wrong".** Every disagreement is information: name the simplification, estimate its size, and add it to the model. That is how you will calibrate Vidur in [Week 38](../../w38/).
