---
course: "ml-systems"
week: 23
kind: "lesson"
order: 1
title: "Why share a GPU at all"
minutes: 8
summary: "Where does idle GPU capacity come from in real fleets, and what exactly must a sharing scheme protect when urgent and patient work run on one accelerator?"
covers:
  - "Four sources of idle GPU capacity, with production numbers"
  - "Latency-critical versus best-effort work, and the sharing objective"
  - "Why nvidia-smi utilisation misleads, and which metrics to use instead"
chapters:
  - { t: "0:00", title: "One engine, one GPU: the assumption we now drop" }
  - { t: "1:10", title: "Four sources of idle capacity" }
  - { t: "3:10", title: "Latency-critical and best-effort work" }
  - { t: "4:30", title: "Worked example: a 30 Hz policy on the Entry tier" }
  - { t: "5:30", title: "Measuring utilisation correctly" }
  - { t: "6:50", title: "The map of this week" }
recap:
  - "Idle GPU capacity comes from peak provisioning, many lightly used models, oversized allocations and the gap between online and offline load."
  - "A latency-critical job has a deadline; best-effort work only wants throughput; the goal is the most best-effort throughput with deadlines met at a target probability."
  - "A 30 Hz policy that needs 8 ms per inference leaves about 76% of each period free, but that free time is only usable if the policy starts and runs on time."
  - "nvidia-smi utilisation counts time with any kernel running, so a single tiny kernel reads as 100%; use DCGM's SM activity, occupancy and DRAM activity to judge sharing."
---

Until now every week of this course has assumed that one inference engine owns one GPU. Real fleets do not work that way for long. This lesson asks why: where does unused GPU capacity come from, how large is it, and what must any scheme that fills it promise to the work that was there first?

## Where the idle capacity comes from

Three situations keep recurring. Online inference is provisioned for peak load, so outside the peak much of the capacity idles. A long tail of models each needs "a GPU" while using a fraction of one. And robots must run a control policy, a perception stack and a language model on the same board. All three ask one question: can two kinds of work share one accelerator so that the urgent work is never late and the patient work soaks up everything else?

Here are the four sources, with numbers reported by recent systems papers:

- **Peak provisioning.** Interactive traffic is diurnal (it follows the day). A service sized for its daily peak at its latency SLO (service-level objective, the latency target it promises) runs well below capacity most of the day. [Week 30](../../w30/) builds the cost picture.
- **Model fragmentation.** A marketplace of many models gives each one a GPU or a few, although most receive little traffic. Aegaeon (SOSP 2025) reports that pooling a model marketplace at token-level granularity cut the GPUs needed for the models it served from 1,192 to 213 in a production beta of more than three months. That is an 82% reduction.
- **Right-sizing.** Even a busy job rarely needs every SM (streaming multiprocessor, the GPU's basic compute unit). LithOS (SOSP 2025) reports that giving each kernel only the compute units it needs saves about a quarter of GPU capacity on average, at under 4% performance cost.
- **Online and offline mix.** Valve (2026) co-locates offline LLM work with online serving on 8,054 production GPUs. It raises cluster utilisation by 34.6%, which the authors equate to about 2,170 GPUs saved, with online TTFT (time to first token) up by under 5% and TPOT (time per output token) up by under 2%.

These are large numbers in a business whose dominant cost is accelerator time. They also explain why this topic sits between systems research and operations: the mechanisms are low-level, but the payoff is fleet-level.

## Two kinds of work

We need names for the two sides of the bargain.

A **latency-critical (LC)** job has a deadline. It is typically periodic or request-driven: a 30 Hz perception or policy loop, the decode step of an interactive chat whose TPOT has an SLO, or a fraud-scoring call with a 20 ms budget.

**Best-effort (BE)** work is work whose value is throughput. Examples are offline batch inference, evaluation runs, embedding backfills, and training or fine-tuning jobs. Nobody waits on any single BE kernel.

<div class="keyidea">The sharing problem is to maximise best-effort throughput subject to the latency-critical jobs meeting their deadlines with a target probability. Every mechanism this week is judged against that one objective.</div>

### Worked example: a policy loop on the Entry tier

Take a robot policy that runs at 30 Hz on the Entry tier (an 8 GB consumer GPU, RTX 4060 class).

1. The period is 1,000 ms / 30 = 33.3 ms.
2. Suppose one inference takes C = 8 ms when the GPU is otherwise idle. (You measure the real number in [Lab 1](../lab01-setup-and-baselines/).)
3. The GPU is busy 8 / 33.3 = 24% of each period.
4. So up to 1 − 0.24 = 76% of the GPU is available for BE work.

That 76% is the prize. The whole difficulty is in one question. When the LC job is released and the GPU is busy with BE work, how long until the LC job runs, and how fast does it run once it does? [Lesson 23.2](../l02-interference-model/) turns that question into a formula.

## Measuring utilisation correctly

Before you decide that a GPU has room to share, you need a metric that tells the truth.

`nvidia-smi`'s "GPU utilisation" is the fraction of the sample period in which at least one kernel was executing. A single small kernel occupying 1 of an H100's 132 SMs counts as 100%. That metric says whether the GPU is ever idle, not how much of it is used.

For sharing decisions, use the profiling metrics that DCGM (NVIDIA's Data Center GPU Manager) exposes:

| Metric | What it measures | What it tells you about sharing |
|---|---|---|
| SM activity | fraction of time SMs have at least one resident warp | low values mean idle compute to lend |
| SM occupancy | resident warps relative to the maximum | low values mean each SM is underfilled |
| DRAM activity | fraction of time the memory interface is busy | high values mean bandwidth is already contested |

A GPU showing "100% utilisation" with 15% SM activity is an ideal candidate for spatial sharing. A GPU with high DRAM activity is a poor candidate even if its SMs look idle, because memory bandwidth is what the LC job will fight for. Keep that warning in mind: it returns in [Lesson 23.4](../l04-mps-mig-green-contexts/) and [Exercise 6](../ex06-bandwidth-interference/).

## The map of this week

This week is also the start of research Direction A on the [Research tab](../../research/): GPU sharing that knows how much delay a deadline job tolerates. A robot policy that uses action chunking does not need its next inference "as soon as possible". It needs it before the current chunk runs out, and that slack can be hundreds of milliseconds. Whether a scheduler can turn that slack into BE throughput is the question the labs start to measure.

The lessons build the picture in order:

<div class="flow"><div><b>23.2 Model</b><small>R = s·C + B + J</small></div><div><b>23.3 to 23.4 Hardware menu</b><small>time slicing, priorities, MPS, MIG, green contexts</small></div><div><b>23.5 to 23.6 Preemption</b><small>from REEF to Berth</small></div><div><b>23.7 Co-serving</b><small>inside the LLM engine</small></div><div><b>23.8 Theory</b><small>real-time scheduling</small></div><div class="hot"><b>23.9 to 23.10 Frontier</b><small>delay tolerance, open problems</small></div></div>

Later weeks pick up the threads: [Week 32](../../w32/) develops real-time inference, [Week 33](../../w33/) VLA serving, and [Week 30](../../w30/) the fleet-level cost picture. Next, we write down the formula that every sharing mechanism tries to keep small.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://www.cs.cmu.edu/~csd-phd-blog/2025/lithos/">LithOS: a GPU operating system for efficient machine learning</a> (LithOS authors, CMU CSD PhD blog, 2025): short, clear account of why time slicing, MPS and MIG each fall short, before reading any paper.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2604.07874">Valve</a> (2026): production online/offline co-location on 8,054 GPUs with sub-millisecond compute preemption and rate-limited memory reclamation.</li>
<li><span class="tag">Paper</span><a href="https://ennanzhai.github.io/pub/sosp25-aegaeon.pdf">Aegaeon</a> (SOSP 2025): token-level auto-scaling for many models per GPU, with production savings.</li>
</ul>
