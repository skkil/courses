---
course: "ml-systems"
week: 23
kind: "lesson"
order: 3
title: "Time slicing and stream priorities"
minutes: 10
summary: "What does the GPU do by default when two processes compete, what do stream priorities add inside one process, and how long does each make a deadline job wait?"
covers:
  - "CUDA contexts, the hardware time slicer and compute preemption"
  - "The time-slicing response formula and why it roughly doubles response time"
  - "Stream priorities: a hint that does not preempt running kernels"
  - "Kernel length as a scheduling parameter (a prefill GEMM example)"
chapters:
  - { t: "0:00", title: "Two processes, one GPU: who runs?" }
  - { t: "1:10", title: "Contexts and the time slicer" }
  - { t: "3:00", title: "Response time under time slicing" }
  - { t: "5:00", title: "Stream priorities: priority without preemption" }
  - { t: "7:00", title: "Worked example: blocked by a prefill GEMM" }
  - { t: "9:00", title: "Recap" }
recap:
  - "Each CUDA process has its own context, and the GPU time-slices between contexts with instruction-level compute preemption but without any priority."
  - "Under equal time slicing a long latency-critical job takes about twice its exclusive time, so a job of 18 ms misses a 33.3 ms deadline even though the GPU is idle half the time."
  - "Stream priorities only order pending work within one process; they never preempt a running kernel and do not apply to memory copies."
  - "Under drain semantics the blocking term equals the remaining length of the best-effort kernel, so kernel length becomes a scheduling parameter."
---

[Lesson 23.2](../l02-interference-model/) wrote response time as R = s·C + B + J. Now we look at the two temporal mechanisms every NVIDIA GPU already offers: time slicing between processes, and stream priorities inside one process. The surprise is that each gives you exactly half of what you need.

## Contexts and the time slicer

Each process that uses CUDA creates a **context**: its own virtual address space, page tables and channels (command queues) on the GPU. When two processes both have work, the GPU does not run their kernels at the same time. A hardware scheduler **time-slices** between contexts: it runs one for a slice, then switches.

Since the Pascal generation, compute work can be preempted at instruction granularity. The GPU saves the running context's registers and shared memory to device memory and switches to another context. The Pascal tuning guide calls this compute preemption. Berth's authors summarise the commodity behaviour this way: the time slicer preempts a running kernel within a fraction of a millisecond, and also switches when one context runs out of work.

Time slicing therefore gives two things: preemption and address-space isolation. What it does not give is priority. The slicer alternates fairly among runnable contexts, and there is no supported way to tell it that one process is urgent.

Kubernetes inherits the same limits. The NVIDIA device plugin's time-slicing mode simply advertises one GPU as several replicas. The GPU Operator documentation states that the replicas have no memory or fault isolation between them, and that the time each gets is not proportional to the replicas requested.

## Response time under time slicing

We now derive how long an LC job of length C takes when it alternates with one BE process. Let q be the slice length and δ the cost of one context switch.

The job may arrive in the middle of a BE slice, so it first waits a residual u between 0 and q. It then runs ⌈C/q⌉ slices of its own. Between consecutive LC slices sits one BE slice, and each such gap costs two switches (out and back). One more switch brings the LC job in at the start:

<div class="formula">R ≈ u + C + (⌈C/q⌉ − 1)(q + 2δ) + δ &nbsp;&nbsp; (roughly 2C for C ≫ q)</div>

The intuition is simple: for a long job, every slice of its own is matched by a slice of the neighbour, so it takes about twice as long. Let us check with numbers (q = 2 ms, δ = 0.1 ms, worst case u = q):

| C (ms) | Slices needed | R worst case (ms) | Meets 33.3 ms? |
|---|---|---|---|
| 8 | 4 | 2 + 8 + 3 × 2.2 + 0.1 = 16.7 | yes |
| 18 | 9 | 2 + 18 + 8 × 2.2 + 0.1 = 37.7 | no |

Even with u = 0, the 18 ms job takes 35.7 ms and misses. It misses although the GPU is idle for half of every period from its own point of view. That is the cost of fairness without priority.

Shorter slices reduce u but add switches. With q = 0.5 ms and the same δ, the 8 ms job needs 16 slices and its worst case rises to 0.5 + 8 + 15 × 0.7 + 0.1 = 19.1 ms. Short slices help short jobs, whose response is dominated by u; they hurt long ones. Some data-centre drivers let an administrator change the slice length. Check the `nvidia-smi` documentation for your driver before relying on it, and assume the default otherwise.

## Stream priorities: priority without preemption

Inside one context, work is submitted to **streams** (ordered queues of kernels and copies). Streams can be created with a priority: `cudaStreamCreateWithPriority` in CUDA, or in PyTorch:

```python
import torch
hi = torch.cuda.Stream(priority=-5)   # lower number = higher priority
lo = torch.cuda.Stream(priority=0)    # values outside the device range are clamped
```

The CUDA Runtime API documentation is explicit about the semantics, and every word matters:

1. Priority is a hint that the scheduler should prefer pending work from higher-priority streams.
2. It does not preempt work that is already executing.
3. It applies to kernels, not to memory copies.

In practice, the block scheduler dispatches thread blocks of the high-priority kernel as SMs free up. If the BE kernel has many short blocks, the LC kernel starts almost immediately. If each BE block runs for milliseconds (a large GEMM tile loop, or a persistent kernel that never releases its SMs), the LC kernel waits that long.

And once both run, they share memory bandwidth. A bandwidth-bound BE kernel such as an LLM decode GEMV can slow the LC job substantially while occupying few SMs. Finally, stream priorities only help when both jobs live in one process, which is unusual for independent services.

<div class="keyidea">Between processes the GPU gives you preemption but no priority; within a process, stream priorities give you priority but no preemption. Neither alone protects a deadline job.</div>

## Worked example: blocked by a prefill GEMM

Under "drain" semantics (the LC job waits for the BE kernel to finish), the blocking term B equals the BE kernel's remaining length. So how long are real BE kernels?

Take a BE job that emulates LLM prefill on the Entry tier (about 45 TFLOPS effective FP16 and 272 GB/s, an estimate). It multiplies an activation of M × 4096 by a weight of 4096 × 14336.

1. FLOPs for M = 512 rows: 2 × 512 × 4096 × 14336 ≈ 60.1 GFLOP.
2. Arithmetic intensity is about 441 FLOP per byte, above the Entry ridge point of 45 × 10<sup>12</sup> / 272 × 10<sup>9</sup> ≈ 165 FLOP/byte, so the kernel is compute-bound.
3. Time: 60.1 × 10<sup>9</sup> / 45 × 10<sup>12</sup> ≈ 1.3 ms per kernel.
4. For M = 4,096 rows: about 481 GFLOP, so about 10.7 ms.

Now compare the mechanisms. Under stream priorities, the LC job's first kernel can be blocked for up to the duration of the BE kernel's resident blocks. Under time slicing, it waits at most one slice. Under drain semantics, a 10.7 ms BE kernel consumes about a third of a 33.3 ms deadline before the LC job even starts.

Kernel length is therefore a scheduling parameter. That insight drives kernel slicing in [Lesson 23.5](../l05-preemption-inside-the-gpu/), and you will measure the start-delay distribution yourself in [Lab 2](../lab02-time-slicing-and-priorities/). Next, we turn from sharing in time to sharing in space: MPS, MIG and green contexts.

## Go deeper

<ul class="reads">
<li><span class="tag">Docs</span><a href="https://docs.nvidia.com/cuda/archive/13.4.1/cuda-runtime-api/group__CUDART__STREAM.html">CUDA Runtime API: Stream Management</a> (NVIDIA): read the stream-priority paragraphs, which state that priorities do not preempt running work and do not apply to copies.</li>
<li><span class="tag">Docs</span><a href="https://docs.nvidia.com/cuda/archive/13.1.1/pdf/Pascal_Tuning_Guide.pdf">Pascal Tuning Guide</a> (NVIDIA): the description of instruction-level compute preemption introduced with Pascal.</li>
<li><span class="tag">Docs</span><a href="https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/26.7/gpu-sharing.html">GPU Operator: Time-Slicing GPUs in Kubernetes</a> (NVIDIA): how Kubernetes exposes time slicing and the isolation it explicitly does not provide.</li>
</ul>
