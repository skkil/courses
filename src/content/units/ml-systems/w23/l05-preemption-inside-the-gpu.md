---
course: "ml-systems"
week: 23
kind: "lesson"
order: 5
title: "Preemption: drain, save, reset and slice"
minutes: 10
summary: "How quickly can running best-effort GPU work be made to get out of the way, and what do draining, context saving, killing and slicing kernels each cost?"
covers:
  - "Drain versus context save, with an estimate of state size on a Cloud-tier GPU"
  - "Reset-based preemption of idempotent kernels (REEF)"
  - "Interference-aware and block-level scheduling (Orion, Tally, TGS)"
  - "Slicing kernels in space and time (LithOS, Hummingbird)"
chapters:
  - { t: "0:00", title: "The blocking term B is a preemption latency" }
  - { t: "1:00", title: "Drain, context save and the classic work" }
  - { t: "3:10", title: "Reset: kill and restart idempotent kernels" }
  - { t: "4:50", title: "Placement and block-level scheduling" }
  - { t: "6:30", title: "Slicing kernels: LithOS and Hummingbird" }
  - { t: "8:50", title: "Recap" }
recap:
  - "Draining costs the remaining kernel time; saving context costs time proportional to register-file and shared-memory size, tens to hundreds of microseconds on large GPUs."
  - "REEF preempts in microseconds by killing idempotent inference kernels and restarting them later, at the price of lost work and driver access."
  - "Orion schedules by kernel resource profile, Tally preempts at thread-block boundaries, and TGS rate-limits opportunistic jobs in containers."
  - "LithOS and Hummingbird split kernels into short pieces, which bounds blocking at the piece length, at the cost of extra launches and lower per-kernel efficiency."
---

[Lesson 23.4](../l04-mps-mig-green-contexts/) ended with a gap: no built-in mechanism gives both priority and fast preemption. In the model R = s·C + B + J, the blocking term B is set by how quickly running best-effort (BE) work can get out of the way. The literature offers seven families of answers. This lesson covers the five that act inside the GPU or the kernel (drain, context save, reset, block-level slicing and atomisation); [Lesson 23.6](../l06-preemption-from-outside/) covers those that act from outside and compares all seven.

## Drain, context save and the classic work

There are two basic ways to stop a running kernel.

**Drain** means waiting for the kernel to finish. Its cost is the remaining kernel time, which [Lesson 23.3](../l03-time-slicing-stream-priorities/) showed can be 10 ms or more for a prefill GEMM.

**Context save** means storing the running work's state and resuming it later. Its cost is proportional to the size of the register file and shared memory. As a rough estimate for the Cloud tier (H100 SXM, 132 SMs, 256 KB of registers and up to 228 KB of shared memory per SM, 3.35 TB/s):

1. State to save: 132 × (256 + 228) KiB ≈ 65 MB.
2. Writing it at full bandwidth: 65 MB / 3.35 TB/s ≈ 20 µs, and the same again to restore.
3. Pipeline drain and bookkeeping add to this, which is why measured switches sit at tens to hundreds of microseconds on large GPUs.

This is an estimate of a lower bound, not a measurement. It shows why a context switch on a GPU is far more expensive than on a CPU, where a thread's state is a few kilobytes.

The architecture literature explored this trade-off early. Tanasic et al. (ISCA 2014) proposed hardware context switching for GPUs and compared it with draining. Park, Park and Mahlke's Chimera (ASPLOS 2015) chose per SM between switching, draining and flushing (killing idempotent blocks) to meet a preemption-latency target. Pascal-era hardware made instruction-level compute preemption standard, but only between contexts and without a priority interface.

Real-time systems researchers built schedulers above the driver. TimeGraph (USENIX ATC 2011) scheduled GPU commands by priority in the kernel driver. Capodieci et al. (RTSS 2018) implemented EDF (earliest deadline first) with preemption on an embedded NVIDIA GPU.

## Reset: kill and restart idempotent kernels

REEF (Han et al., OSDI 2022) starts from an observation: most DNN inference kernels are **idempotent**, meaning that re-running them from scratch gives the same result, because they read their inputs and write separate outputs.

REEF uses this in two ways:

1. **Reset-based preemption.** When a real-time task arrives, REEF kills the running BE kernels and restarts them later. This achieves microsecond-scale preemption.
2. **Dynamic kernel padding.** It pads real-time kernels with compatible BE kernels to keep the GPU busy while the real-time task runs.

Its full implementation ran on an AMD GPU, where the driver stack is open; a restricted version demonstrated feasibility on NVIDIA. The authors report under 2% added end-to-end latency for real-time tasks and up to 7.7x the throughput of dedicating the GPU to them. The costs are wasted work on every kill and a dependence on idempotence and driver access.

## Placement and block-level scheduling

A second line of work avoids conflicts rather than interrupting them.

- **Orion** (Strati, Ma, Klimovic, EuroSys 2024) profiles each kernel's compute and memory intensity. It schedules BE kernels alongside LC kernels only when their resource profiles are complementary, for example a memory-bound BE kernel next to a compute-bound LC kernel. It intercepts CUDA calls, so applications need no change. This attacks s rather than B.
- **Tally** (2024 preprint) goes below the kernel. It transforms BE kernels so that their thread blocks can be scheduled in slices and preempted at block boundaries. It reports an average 7.2% overhead on the p99 latency of high-priority inference running next to training, against 188.9% for TGS, while keeping over 80% of TGS's throughput.
- **TGS** (NSDI 2023) shares GPUs transparently in containers by adaptively rate-limiting opportunistic jobs. It is the earliest container form of the feed-control idea that Lesson 23.6 develops.

## Slicing kernels: LithOS and Hummingbird

If long kernels cause long blocking, make kernels short. Two recent systems do exactly that.

**LithOS** (Coppock et al., SOSP 2025) is a GPU operating-system layer written in Rust. It:

1. schedules at the granularity of TPCs (pairs of SMs);
2. lets workloads steal idle TPCs from each other;
3. splits kernels into smaller "atoms" to bound head-of-line blocking and allow reallocation mid-kernel;
4. finds the minimum TPCs each atom needs (right-sizing);
5. manages power from in-flight work.

For stacked inference it reports 13x lower tail latency than MPS and, against the best prior system, 3x lower tail latency with 1.6x higher aggregate throughput. For inference stacked with training, it reports 4.7x lower tail latency than MPS.

**Hummingbird** (2026 preprint) targets SLO-oriented preemption on closed-source NVIDIA GPUs. It splits low-priority kernels at the PTX level (NVIDIA's virtual instruction set) into groups capped at roughly 400 µs. It fills small idle bubbles with these pieces, and gives high-priority tasks memory priority over NVLink-backed unified memory. It reports an average preemption delay of about 139 µs (121 to 165 µs across workloads, 4.3x to 6.6x faster than REEF), and a less than 1% drop in high-priority SLO attainment relative to exclusive execution.

<div class="keyidea">Slicing bounds the blocking term at the slice length. You pay for it with extra kernel launches and lower per-kernel efficiency, so the right slice length is the longest one your deadlines allow.</div>

That last point, "the longest slice your deadlines allow", is a quantity we can compute; [Lesson 23.8](../l08-real-time-scheduling-theory/) shows how. First, we look at the systems that get priority without touching kernels at all.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://www.usenix.org/conference/osdi22/presentation/han">Microsecond-scale Preemption for Concurrent GPU-accelerated DNN Inferences</a> (Han et al., OSDI 2022): REEF, reset-based preemption and dynamic kernel padding.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2504.15465">LithOS: An Operating System for Efficient Machine Learning on GPUs</a> (Coppock et al., SOSP 2025): TPC scheduling, kernel atomization, right-sizing and power management.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/pdf/2601.04071">Hummingbird</a> (2026 preprint): PTX-level kernel splitting and bubble filling on closed NVIDIA stacks, with measured preemption delays.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2410.07381">Tally: non-intrusive performance isolation for concurrent deep learning workloads</a> (2024 preprint): block-level scheduling for isolation, with the comparison against TGS quoted in this lesson.</li>
</ul>
