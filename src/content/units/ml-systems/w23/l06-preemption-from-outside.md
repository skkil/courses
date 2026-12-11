---
course: "ml-systems"
week: 23
kind: "lesson"
order: 6
title: "Preemptible queues, feed control and byte budgets"
minutes: 9
summary: "Can we get priority on a closed GPU stack without changing kernels, and how do the seven families of preemption compare on latency, overhead and requirements?"
covers:
  - "XSched's preemptible queue and multi-level hardware model"
  - "Feed control: priority by withholding best-effort submissions (Berth)"
  - "Turning deadline slack into a memory-traffic budget (Ripple)"
  - "A comparison of all preemption families with a worked example"
chapters:
  - { t: "0:00", title: "Priority without touching kernels" }
  - { t: "0:50", title: "XSched: a preemptible queue for any accelerator" }
  - { t: "2:30", title: "Berth: feed control on commodity GPUs" }
  - { t: "4:10", title: "Ripple: memory traffic as the shared resource" }
  - { t: "5:50", title: "Seven families compared, with numbers" }
  - { t: "8:10", title: "Recap" }
recap:
  - "XSched models every accelerator as a preemptible command queue with levels of capability, from withholding unsubmitted commands to interrupting running ones."
  - "Berth adds priority to an unmodified stack by submitting best-effort work only when no latency-critical request needs the GPU, and shortens best-effort time slices to bound blocking."
  - "Ripple converts each CPU task's deadline slack into a byte budget for GPU work on unified-memory edge devices, the closest published idea to slack as a resource."
  - "On a closed stack, controlling what gets submitted is often enough; the remaining choice is how finely best-effort work must be chunked."
---

[Lesson 23.5](../l05-preemption-inside-the-gpu/) shortened the blocking term by changing what happens inside the GPU: killing, saving or slicing kernels. Those methods need driver access or kernel transformations. This lesson looks at the opposite stance: commodity GPUs already preempt quickly through the time slicer, so perhaps all that is missing is a way to decide what gets submitted.

## XSched: a preemptible queue for any accelerator

XSched (Shen et al., OSDI 2025) generalises the problem across accelerators. Its central abstraction is the **XQueue**, a preemptible command queue with a common interface.

A multi-level hardware model lets each device expose what it can:

1. **Level 1, at minimum:** withholding commands that have not been submitted yet.
2. **Higher levels, on better hardware:** deactivating commands that are submitted but not running.
3. **The top level:** interrupting commands that are running.

The authors ported XSched to 10 accelerators (GPUs, NPUs, ASICs, FPGAs) across 7 software platforms and implemented two hardware-agnostic policies. Its significance for this course is the abstraction. Preemption latency is a property of the device and its level, and a scheduler should be written against the level, not the vendor.

## Berth: feed control on commodity GPUs

Berth (2026 preprint) takes the stance stated at the top of this lesson. On commodity GPUs the time slicer already preempts within a fraction of a millisecond ([Lesson 23.3](../l03-time-slicing-stream-priorities/)); what is missing is priority. Berth supplies it by **feed control**:

1. A preloaded shim (a small library loaded before the application) submits BE work only when no LC request needs the GPU.
2. A declared deadline extends the rule to continuous-batching LLM engines, where the "LC request" is an engine step.
3. A shortened BE time slice bounds how long a long BE kernel can delay a request.

It needs no changes to applications, frameworks, kernels or drivers. Across 31 scenario points with MLPerf SLOs and 13 baselines, it meets SLOs within a few percentage points of running inference alone. It delivers 2.7x to 3.5x the BE throughput of the strongest baseline.

The lesson: on a closed stack, controlling what gets submitted is often enough. The yield and slack gates you build in [Lab 3](../lab03-mps-and-gates/) are small versions of this idea.

## Ripple: memory traffic as the shared resource

Ripple (2026 preprint) addresses a different shared resource. On unified-memory edge devices (it is evaluated on DGX Spark), LLM or VLM inference on the GPU slows time-critical CPU tasks through shared memory bandwidth. The platform offers no bandwidth counters or regulation, so the interference cannot be seen, let alone limited, by ordinary tools.

Ripple's method has four steps:

1. Split inference into pausable layer-sized units.
2. Estimate each unit's memory traffic from the model structure.
3. Convert each CPU job's deadline slack into a GPU **byte budget**.
4. Admit GPU work only within the budgets of overlapping CPU jobs, updating the estimates online.

It was the only approach tested that consistently met a 2% CPU deadline-miss target and VLM deadlines while keeping best-effort LLM throughput. It is the closest published work to the idea of turning slack into a resource budget, which is the heart of Direction A ([Lesson 23.9](../l09-delay-tolerance-direction-a/)).

## Seven families compared, with numbers

Here are all the preemption families from this lesson and the last, plus the layer-level yielding of [Lesson 23.7](../l07-online-offline-co-serving/):

<table class="tbl">
<thead><tr><th>Family (examples)</th><th>Bounds B at</th><th>Overhead</th><th>Needs</th><th>Weakness</th></tr></thead>
<tbody>
<tr><td>Drain (stream priorities)</td><td>BE kernel or block length</td><td>none</td><td>one process</td><td>unbounded for long kernels</td></tr>
<tr><td>Context save (time slicer)</td><td>slice, sub-ms switch</td><td>alternation halves speed</td><td>nothing</td><td>no priority</td></tr>
<tr><td>Reset (REEF)</td><td>microseconds</td><td>lost BE work</td><td>idempotent kernels, driver access</td><td>closed stacks</td></tr>
<tr><td>Block-level slicing (Tally, Hummingbird)</td><td>block group, about 0.1 to 0.4 ms</td><td>extra launches</td><td>kernel transformation</td><td>per-kernel engineering</td></tr>
<tr><td>Spatial plus atomisation (LithOS)</td><td>atom length</td><td>small</td><td>TPC control layer</td><td>bandwidth still shared</td></tr>
<tr><td>Feed control (TGS, Berth)</td><td>time slice</td><td>BE idles while LC runs</td><td>an interposer</td><td>LC still slowed by slices</td></tr>
<tr><td>Layer-boundary yield (ConServe, Ripple)</td><td>one layer or sub-layer</td><td>small</td><td>engine integration</td><td>engine-specific</td></tr>
</tbody></table>

### Worked example: the same policy behind a long kernel

Take the 30 Hz policy again (C = 8 ms, J = 1 ms, deadline 33.3 ms) and a BE job running prefill GEMMs of 10.7 ms each on the Entry tier ([Lesson 23.3](../l03-time-slicing-stream-priorities/)). Assume s = 1 once the LC job runs alone, and a 2 ms time slice where one applies (an illustrative value). The worst-case R = C + B + J for each family:

| Family | B (ms) | R (ms) | Margin to 33.3 ms |
|---|---|---|---|
| Drain | 10.7 | 19.7 | 13.6 |
| Feed control with time slicing | 2 | 11.0 | 22.3 |
| Block-level slicing (0.4 ms pieces) | 0.4 | 9.4 | 23.9 |
| Reset | about 0 | about 9 | about 24 |

At a 33.3 ms deadline every family works, and the cheapest one (feed control) leaves a large margin. The expensive machinery only pays off when deadlines tighten. That observation becomes a formula in [Lesson 23.8](../l08-real-time-scheduling-theory/).

<div class="keyidea">Preemption latency only matters relative to the deadline slack. On a closed stack, withholding best-effort submissions plus the hardware time slicer already bounds blocking at about one slice, which is enough whenever the slack is much larger than a slice.</div>

Next, we move up a layer: what changes when the scheduler is the LLM engine itself, which knows about tokens, layers and KV blocks?

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://www.usenix.org/conference/osdi25/presentation/shen-weihang">XSched: Preemptive Scheduling for Diverse XPUs</a> (Shen et al., OSDI 2025): the XQueue abstraction and a multi-level hardware model across ten accelerators.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2611.25091">Berth</a> (2026 preprint): priority added from outside an unmodified GPU stack by controlling best-effort submission; the nearest baseline for Direction A.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2611.01067">Ripple</a> (2026 preprint): deadline slack converted into GPU memory-traffic budgets on unified-memory edge devices.</li>
</ul>
