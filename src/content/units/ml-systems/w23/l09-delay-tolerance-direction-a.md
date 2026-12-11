---
course: "ml-systems"
week: 23
kind: "lesson"
order: 9
title: "Delay tolerance: what slack is worth"
minutes: 9
summary: "If a deadline job such as an action-chunking robot policy tolerates hundreds of milliseconds of delay, how much more GPU can best-effort work use, and what would a slack-aware scheduler do differently?"
covers:
  - "Why action-chunking policies have long, time-varying deadlines"
  - "Robot density per GPU from slack-aware admission"
  - "Reading the simulator's trade-off between miss rate and best-effort share"
chapters:
  - { t: "0:00", title: "As soon as possible versus before the chunk runs out" }
  - { t: "1:10", title: "Real-Time Chunking in one picture" }
  - { t: "2:50", title: "Worked example: robots per GPU" }
  - { t: "4:40", title: "A slack-aware gate in a simple model" }
  - { t: "7:10", title: "What the table does and does not show" }
recap:
  - "An action-chunking policy needs its next chunk before the current one runs out, so its deadline is often hundreds of milliseconds and changes with chunk length, execution horizon and task phase."
  - "With 50 Hz control, 50-action chunks and a new inference after 25 actions, a 30 ms inference has a 500 ms deadline, so EDF admits about 16 robots per GPU, or 8 while reserving half the GPU."
  - "In the simple simulator, yielding keeps misses near 0.2% but forfeits co-run throughput, always co-running gains throughput but misses about 9% of jobs, and a slack-aware gate gets most of the throughput at about 0.4% misses."
  - "These are model outputs, not measurements; whether the pattern holds on real hardware with real tolerance traces is what the labs and Direction A test."
---

[Lesson 23.8](../l08-real-time-scheduling-theory/) showed that the size of the slack decides how much preemption machinery is needed. This lesson applies that to research Direction A: robot policies that use action chunking have slack that is both large and changing. We first see where the slack comes from, then estimate what it is worth in robots per GPU and in best-effort throughput.

## Real-Time Chunking in one picture

Many modern robot policies predict a **chunk** of future actions at once (say 50 actions), and the robot executes them one per control step. Real-Time Chunking (RTC; Black, Galliker and Levine, 2025) runs such a policy asynchronously:

<div class="flow"><div><b>Execute</b><small>the robot plays the current chunk</small></div><div><b>Trigger</b><small>after some actions, start the next inference</small></div><div><b>Freeze</b><small>actions that will run during the inference delay stay fixed</small></div><div class="hot"><b>Inpaint</b><small>the rest of the new chunk is generated to join smoothly</small></div></div>

The authors report that RTC is robust to inference delay and maintains high success rates with significant latency, across 12 dynamic simulated tasks and 6 real bimanual tasks. Training-time variants and other asynchronous schemes (for example VLASH) push in the same direction.

The systems consequence is the point of this lesson. The policy's deadline is not "the control period". It is "before the current chunk runs out". That slack changes with the chunk length, the execution horizon and the task phase.

<div class="keyidea">For an action-chunking policy, the deadline is the time left in the current chunk, not the control period. That slack is large and time-varying, and a scheduler that knows it can hand most of it to best-effort work.</div>

## Worked example: robots per GPU

Take illustrative parameters:

- Control at 50 Hz, so one action every 20 ms.
- Chunks of 50 actions, which last 50 × 20 ms = 1 s.
- A new inference is triggered after 25 actions have executed.
- Inference takes C = 30 ms alone on a Cloud-tier GPU (an assumption).

Now the steps:

1. **Deadline.** The next chunk is needed before the remaining 25 actions run out: 25 × 20 ms = 500 ms.
2. **"As soon as possible" view.** If we demand a result within one 20 ms control step, the job is infeasible even on a dedicated GPU, because 30 ms > 20 ms.
3. **Slack-aware view.** Each robot needs one 30 ms inference every 500 ms, a utilisation of 30 / 500 = 0.06. Under EDF (Σ U ≤ 1), a GPU admits ⌊1 / 0.06⌋ = 16 robots at 96% utilisation.
4. **Reserving half the GPU for BE work.** 8 robots use 8 × 0.06 = 48% of the GPU.

Robion's reported 64 robots on four GPUs (16 per GPU, across 8 models; [Lesson 23.7](../l07-online-offline-co-serving/)) is in the same range. That suggests that slack-aware admission, not raw speed, is what sets robot density.

## A slack-aware gate in a simple model

How much BE throughput does knowing the slack buy, at a given miss rate? The toy model from [Lesson 23.2](../l02-interference-model/), implemented in the [Lab 4 simulator](../lab04-sharing-simulator/), makes the trade-off concrete. Its inputs:

- LC job: C = 8 ms median with log-normal jitter (σ = 0.15), period 33.3 ms, 20,000 jobs.
- Each job's tolerated delay drawn uniformly from 10 to 60 ms.
- BE kernels of 1.5 ms, time slice 2 ms, switch cost 0.1 ms.
- Co-run slowdown s = 1.8 for LC, and BE progress at 0.6 of its alone rate while co-running.

The four policies:

1. **Yield:** BE work is gated while the LC job runs; the LC job waits only for the BE kernel in flight.
2. **Time slicing:** LC and BE alternate equal slices.
3. **Co-run always:** spatial sharing (MPS-like), with mutual slowdown.
4. **Slack-aware:** co-run if the slowed job (with a 1.3x safety factor) still fits its tolerance; otherwise yield.

<table class="tbl">
<thead><tr><th>Policy</th><th class="n">LC miss rate</th><th class="n">LC p99 (ms)</th><th class="n">BE share of GPU</th></tr></thead>
<tbody>
<tr><td>Yield (BE gated while LC runs)</td><td class="n">0.2%</td><td class="n">12.2</td><td class="n">0.757</td></tr>
<tr><td>Time slicing</td><td class="n">13.8%</td><td class="n">23.7</td><td class="n">0.729</td></tr>
<tr><td>Co-run always (MPS-like)</td><td class="n">9.4%</td><td class="n">20.5</td><td class="n">0.825</td></tr>
<tr><td>Slack-aware (co-run if it fits, else yield)</td><td class="n">0.4%</td><td class="n">20.4</td><td class="n">0.813</td></tr>
</tbody></table>

We re-ran the simulator with exactly these inputs (`sim_share.py --C 8 --K 1.5 --Dmin 10 --Dmax 60`, seed 1) and obtained the same values.

## What the table does and does not show

These are outputs of a deliberately simple model, not measurements. They show the shape of the argument:

- Yielding protects the deadline but forfeits co-run throughput: BE work gets 0.757 of the GPU.
- Always co-running gains throughput (0.825) but misses whenever the tolerance is tight, because a slowed 8 ms job takes about 14 ms and some jobs tolerate only 10 ms.
- A scheduler that knows each job's tolerance gets most of the co-running throughput (0.813) with nearly the miss rate of yielding (0.4%).

Notice that the slack-aware p99 (20.4 ms) is higher than yield's (12.2 ms), yet its miss rate is still low. The scheduler deliberately spends slack where the job can afford it. Latency percentiles alone would rank the policies wrongly; deadline misses are the right metric.

Whether this holds on real hardware, with real interference and real tolerance distributions, is what the lab problems begin to test. The last lesson places this question among the open problems of the field.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2506.07339">Real-Time Execution of Action Chunking Flow Policies</a> (Black, Galliker, Levine, 2025): Real-Time Chunking, the source of the delay tolerance that Direction A exploits.</li>
<li><span class="tag">Code</span><a href="https://huggingface.co/docs/lerobot/rtc">LeRobot: Real-Time Chunking</a> (Hugging Face): an implementation of asynchronous chunked execution, useful for generating realistic tolerance traces for the open problems.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2609.12075">Robion</a> (2026 preprint): intra-GPU stage disaggregation and slack-ordered co-location for VLA serving.</li>
</ul>
