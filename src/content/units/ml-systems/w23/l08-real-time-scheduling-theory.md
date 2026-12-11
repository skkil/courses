---
course: "ml-systems"
week: 23
kind: "lesson"
order: 8
title: "Real-time scheduling theory for shared GPUs"
minutes: 10
summary: "What do rate-monotonic, EDF, response-time analysis and mixed-criticality scheduling tell us about sharing a GPU, and how long may a non-preemptible chunk of best-effort work be?"
covers:
  - "Liu and Layland utilisation bounds for rate-monotonic and EDF scheduling"
  - "Response-time analysis with blocking, worked on two GPU tasks"
  - "The largest non-preemptible best-effort chunk, Q_max = D − s·C − J"
  - "Mixed criticality, SCHED_DEADLINE and what does not transfer to GPUs"
chapters:
  - { t: "0:00", title: "Fifty years of the CPU version of this problem" }
  - { t: "0:50", title: "Utilisation bounds: rate-monotonic and EDF" }
  - { t: "2:40", title: "Response-time analysis with blocking" }
  - { t: "4:40", title: "How long may a best-effort chunk be?" }
  - { t: "6:30", title: "Mixed criticality and budgets" }
  - { t: "8:30", title: "What does not transfer: preemption cost" }
recap:
  - "Periodic tasks with deadlines equal to periods are schedulable under EDF if total utilisation is at most 1, and under rate-monotonic if it is at most n(2^(1/n) − 1), which tends to ln 2 ≈ 0.69."
  - "Response-time analysis adds a blocking term equal to the longest lower-priority non-preemptible section, which on a GPU is a kernel, block, slice, layer or atom."
  - "For one deadline job, the longest best-effort chunk that is safe is about Q_max = D − s·C − J, minus a margin; slicing finer only adds overhead."
  - "Mixed-criticality scheduling contributes admission control, budgets enforced by throttling and criticality modes; what does not transfer is cheap preemption, especially of KV memory."
---

[Lesson 23.6](../l06-preemption-from-outside/) ended with an observation: expensive preemption only pays off when deadlines are tight. Real-time scheduling has solved the CPU version of this question for fifty years. Its results transfer to GPUs once we identify the GPU's equivalent of a non-preemptive section, and they give us a formula for how finely best-effort work must be chopped.

## Utilisation bounds: rate-monotonic and EDF

The classic setting is a set of n periodic tasks. Task i releases a job every T<sub>i</sub> (its period), each job needs C<sub>i</sub> of execution, and its deadline equals the next release. The task's **utilisation** is U<sub>i</sub> = C<sub>i</sub>/T<sub>i</sub>.

Liu and Layland (1973) proved two results:

- Under **rate-monotonic (RM)** scheduling (fixed priorities, shorter period means higher priority), the set is schedulable if Σ U<sub>i</sub> ≤ n(2<sup>1/n</sup> − 1).
- Under **earliest-deadline-first (EDF)** scheduling (dynamic priorities, the nearest deadline runs first), the set is schedulable if and only if Σ U<sub>i</sub> ≤ 1.

The RM bound shrinks as tasks are added:

| n | 1 | 2 | 3 | 4 | 10 | many |
|---|---|---|---|---|---|---|
| RM bound | 1.000 | 0.828 | 0.780 | 0.757 | 0.718 | ln 2 ≈ 0.693 |

The RM bound is sufficient, not necessary: a set above it may still be schedulable (sets whose periods divide each other reach 1). To decide exactly, we need response-time analysis.

## Response-time analysis with blocking

For fixed priorities, the worst-case response time R<sub>i</sub> of task i is the smallest solution of:

<div class="formula">R<sub>i</sub> = C<sub>i</sub> + B<sub>i</sub> + Σ<sub>j ∈ hp(i)</sub> ⌈R<sub>i</sub>/T<sub>j</sub>⌉ C<sub>j</sub>, &nbsp;&nbsp; B<sub>i</sub> = longest lower-priority non-preemptible section</div>

Here hp(i) is the set of higher-priority tasks; each of them can run ⌈R<sub>i</sub>/T<sub>j</sub>⌉ times while task i is pending. We solve it by iteration: start from R = C + B + Σ C<sub>j</sub>, substitute, and repeat until R stops changing.

On a GPU, the BE work's longest non-preemptible section is a kernel, a block, a slice, a layer or an atom, depending on the mechanism of [Lesson 23.5](../l05-preemption-inside-the-gpu/).

### Worked example: a policy and a perception task

Two LC tasks share an Entry-tier GPU with BE work (illustrative values):

- Perception: C = 5 ms, T = 20 ms (higher priority under RM).
- Policy: C = 8 ms, T = D = 33.3 ms.

Total utilisation is 5/20 + 8/33.3 = 0.25 + 0.24 = 0.49, below the n = 2 bound of 0.828. Now add blocking by BE work and find the policy's R:

1. BE kernels of 1.5 ms: start at R = 8 + 1.5 + 5 = 14.5. Then ⌈14.5/20⌉ = 1, so R = 14.5 ms. Converged, well within 33.3 ms.
2. BE prefill GEMMs of 10.7 ms ([Lesson 23.3](../l03-time-slicing-stream-priorities/)): start at R = 8 + 10.7 + 5 = 23.7. Now ⌈23.7/20⌉ = 2, so R = 8 + 10.7 + 10 = 28.7. Then ⌈28.7/20⌉ = 2 again, so R = 28.7 ms. It still fits, but the margin fell from 18.8 ms to 4.6 ms.

The long BE kernel did not just add its own length; it pushed the policy past a second release of the perception task.

## How long may a best-effort chunk be?

Limited-preemption scheduling theory turns the analysis around and asks a practical question: what is the longest BE chunk we can allow? For one LC task with deadline D, exclusive time C, co-run slowdown s and jitter J, the blocking term must satisfy s·C + B + J ≤ D. So the largest chunk is:

<div class="formula">Q<sub>max</sub> = D − s·C − J &nbsp;&nbsp; (minus a safety margin)</div>

Chunking finer than Q<sub>max</sub> only adds overhead.

### Worked example: chunk size for a policy and a prefill

Inputs: LC with C = 8 ms, s = 1.2 (light co-run slowdown with a gate), J = 1 ms.

1. With D = 33.3 ms: Q<sub>max</sub> ≈ 33.3 − 9.6 − 1 = 22.7 ms. BE kernels up to about 20 ms need no slicing at all.
2. With D = 12 ms: Q<sub>max</sub> ≈ 12 − 9.6 − 1 = 1.4 ms. A 4,096-row prefill GEMM (about 10.7 ms on the Entry tier) must be sliced into 10.7 / 1.4 ≈ 7.6, so about eight pieces. Or prefill must be chunked at the engine level ([Week 19](../../w19/)), which is the same idea.

<div class="keyidea">The size of the slack, not the existence of a deadline, decides how much machinery is needed. Large slack allows coarse chunks and simple gates; small slack forces kernel slicing or sub-layer yielding.</div>

## Mixed criticality and budgets

Vestal (RTSS 2007) introduced **mixed-criticality** scheduling. Each task has several execution-time estimates of increasing assurance. The system guarantees high-criticality tasks under pessimistic estimates, while letting low-criticality tasks run under optimistic ones and dropping them if a high-criticality task overruns. The survey by Burns and Davis covers the large literature that followed.

Linux's **SCHED_DEADLINE** implements a constant-bandwidth server. Each task declares a runtime, a deadline and a period; the kernel admits it only if total bandwidth fits; and overruns are throttled.

Three ideas transfer directly to GPUs:

1. **Admission control by utilisation.** Admit LC jobs only while Σ U stays under the bound.
2. **Per-job budgets enforced by throttling.** Berth's feed control and Ripple's byte budgets ([Lesson 23.6](../l06-preemption-from-outside/)) are budgets.
3. **Criticality modes.** BE work is shed when LC work overruns.

## What does not transfer: preemption cost

The idea that does not transfer cleanly is preemption cost. CPU context switches take microseconds and cost little. GPU preemption costs from microseconds (reset) to a fraction of a millisecond (the slicer), plus wasted or saved state. And KV memory cannot be preempted cheaply at all ([Lesson 23.7](../l07-online-offline-co-serving/)).

GPU mixed-criticality scheduling is therefore a problem of choosing chunk sizes and memory reservations, not only priorities. Next, we apply this to the case that motivates Direction A: a robot policy whose slack is large and changes over time.

## Go deeper

<ul class="reads">
<li><span class="tag">Classic paper</span><a href="https://www.cis.upenn.edu/~lee/07cis505/Lec/liu73scheduling.pdf">Scheduling Algorithms for Multiprogramming in a Hard-Real-Time Environment</a> (Liu and Layland, JACM 1973): rate-monotonic and EDF utilisation bounds used in Lesson 23.8.</li>
<li><span class="tag">Book</span><a href="https://eprints.whiterose.ac.uk/183619/1/MCS_review_v13.pdf">Mixed Criticality Systems: A Review</a> (Burns and Davis, University of York, regularly updated): the survey to read after Vestal; use its index to find limited-preemption and budget-enforcement results.</li>
<li><span class="tag">Docs</span><a href="https://docs.kernel.org/7.2/scheduler/sched-deadline.html">Deadline Task Scheduling</a> (Linux kernel documentation): SCHED_DEADLINE and its constant-bandwidth server, the CPU model for GPU budgets.</li>
</ul>
