---
course: "ml-systems"
week: 23
kind: "lesson"
order: 4
title: "Spatial sharing: MPS, MIG and green contexts"
minutes: 10
summary: "What do MPS, MIG and green contexts let two jobs share at the same time, and which guarantees about priority, memory and faults does each one leave out?"
covers:
  - "How MPS runs several processes in one hardware context, and its knobs"
  - "What MIG isolates, and why it cannot follow load"
  - "Green contexts and TPC masks inside one process"
  - "The full menu of sharing mechanisms in one table"
chapters:
  - { t: "0:00", title: "Running two jobs at the same time" }
  - { t: "0:50", title: "MPS: one shared context for many processes" }
  - { t: "3:20", title: "MIG: hard partitions with real isolation" }
  - { t: "5:00", title: "Green contexts and TPC masks" }
  - { t: "6:30", title: "The menu in one table" }
  - { t: "8:00", title: "Engineer's view: priority, preemption and memory" }
recap:
  - "MPS funnels several processes into one hardware context so their kernels run concurrently, with a static SM cap and an optional memory cap, but no preemption and shared fate on faults."
  - "MIG gives dedicated SMs, L2, memory controllers and DRAM per instance, which is real isolation, but its profiles are fixed and reconfiguration takes on the order of a second."
  - "Green contexts and TPC masks split SMs inside one process, but nothing in this family partitions memory bandwidth or L2."
  - "Between processes there is preemption but no priority; within a process there is priority but no preemption; MPS runs together but not fairly; MIG isolates but cannot move."
---

[Lesson 23.3](../l03-time-slicing-stream-priorities/) showed that time slicing makes a long deadline job take about twice its exclusive time, because the two jobs never run at once. The obvious fix is to let them run at the same time on different parts of the GPU. This lesson covers the three ways to do that, and what each costs in the terms of R = s·C + B + J.

## MPS: one shared context for many processes

The **Multi-Process Service (MPS)** funnels the work of several client processes into one shared hardware context owned by an MPS server. Kernels from different processes then actually run concurrently on different SMs. This removes time-slice alternation and context-switch cost, and raises throughput when individual jobs cannot fill the GPU.

The NVIDIA MPS documentation gives the facts you need:

- MPS is supported on Linux and QNX. The control daemon is `nvidia-cuda-mps-control`. Pipe and log locations are set with `CUDA_MPS_PIPE_DIRECTORY` and `CUDA_MPS_LOG_DIRECTORY` (defaults `/tmp/nvidia-mps` and `/var/log/nvidia-mps`).
- Since Volta, each client has its own GPU address space. But fault isolation is limited: a fatal GPU fault in one client is reported to all clients sharing the GPU, and the server must recover before new work runs.
- `CUDA_MPS_ACTIVE_THREAD_PERCENTAGE` limits the fraction of threads (effectively SMs) a client can use. The lowest applicable setting among daemon, process and context wins. `CUDA_MPS_PINNED_DEVICE_MEM_LIMIT` caps a client's device memory.
- `CUDA_MPS_CLIENT_PRIORITY` sets a client's priority (the documentation's examples are 0 for normal and 1 for below normal). The documentation states that CUDA priority levels are not guarantees of execution order.

MPS thus gives concurrency and a static SM cap. It does not give preemption between clients, bandwidth partitioning or separate fault domains. LithOS's authors observe that under MPS the client that submits the most work tends to dominate. In model terms, MPS drives B toward zero and pushes s above 1.

## MIG: hard partitions with real isolation

**Multi-Instance GPU (MIG)** partitions supported data-centre GPUs into instances with dedicated SMs, L2 slices, memory controllers and DRAM. The MIG user guide lists the A100, A30, H100, H200 and Blackwell data-centre parts among others, most offering up to seven instances. MIG is not available on consumer GPUs.

MIG is the only mechanism in this lesson with real performance isolation and separate fault domains. That makes it the right tool for multi-tenant isolation, which [Week 35](../../w35/) covers. For sharing between LC and BE work it has three limits:

1. **Granularity.** Instances come from a fixed menu of profiles, so leftover capacity is stranded.
2. **Reconfiguration time.** The LithOS authors report on the order of a second, far too slow to follow request-level load.
3. **No lending.** An idle instance's SMs cannot be lent to a busy neighbour.

## Green contexts and TPC masks

**Green contexts** (CUDA driver API, CUDA 12.4 and later) let one process create contexts bound to a subset of SMs. A single engine can then pin its latency-critical stream to some SMs and its background work to others, without MPS.

Earlier, Bakita and Anderson (RTAS 2023) showed how to restrict kernels to chosen TPCs (texture processing clusters, pairs of SMs) on unmodified NVIDIA GPUs through an undocumented mechanism, released as libsmctrl. Their RTAS 2024 paper documents how NVIDIA GPUs actually dispatch and time-slice work, and is the best source on what the hardware queues do. LithOS builds its TPC-level scheduler on this kind of control.

None of these partitions memory bandwidth or L2. Spatial isolation of compute is not isolation of the memory system: a decode-heavy neighbour on disjoint SMs can still slow the LC job, as [Exercise 6](../ex06-bandwidth-interference/) quantifies.

## The menu in one table

Here is everything from this lesson and the previous one, side by side:

<table class="tbl">
<thead><tr><th>Mechanism</th><th>Division</th><th>Priority</th><th>Preempts running work</th><th>Memory isolation</th><th>Fault isolation</th><th>Reconfiguration</th></tr></thead>
<tbody>
<tr><td>Time slicing (default, multi-process)</td><td>time</td><td>none, fair alternation</td><td>yes, context save</td><td>address spaces only</td><td>yes</td><td>none needed</td></tr>
<tr><td>Stream priorities (one process)</td><td>concurrent in one context</td><td>hint</td><td>no</td><td>none</td><td>none</td><td>per stream</td></tr>
<tr><td>MPS</td><td>concurrent SMs</td><td>hint</td><td>no</td><td>address spaces; optional memory cap</td><td>shared fate</td><td>per client start</td></tr>
<tr><td>Green contexts, TPC masks</td><td>SM subsets</td><td>by placement</td><td>no</td><td>none (same process)</td><td>none</td><td>fast, in process</td></tr>
<tr><td>MIG</td><td>hardware slices incl. memory</td><td>not needed</td><td>not needed</td><td>full, incl. bandwidth</td><td>yes</td><td>about a second</td></tr>
</tbody></table>

<div class="callout"><p style="margin:0"><b>One line to remember.</b> Between processes there is preemption but no priority; within a process there is priority but no preemption; MPS runs together but not fairly; MIG isolates but cannot move. Every research system in the next lessons fills one of these gaps.</p></div>

<div class="keyidea">No built-in mechanism combines priority, fast preemption and memory isolation while still following load. The research systems of the next two lessons each add one missing piece.</div>

## Engineer's view: priority, preemption and memory

Backend engineers have met this problem before, on CPUs. The box below draws the production lesson.

<div class="lens"><h4>Priority and preemption must come together, and memory is the noisy neighbour you forget</h4><p style="margin:0">Backend engineers know this problem from CPUs: a batch job on the same host evicts the API server's cache lines and eats memory bandwidth, and the p99 latency of the service rises with no change in its own code. Cluster managers answered with priority classes, cgroup CPU shares, CPU pinning and eviction of batch work. The GPU stack has each tool in a weaker form. Two rules carry over. First, isolation needs both priority (who goes first) and preemption (how quickly the other gets out of the way); having only one is the most common production mistake, such as raising a stream priority across processes, where it does nothing. Second, the resources that priorities do not reach (memory bandwidth, L2, PCIe, and above all KV memory) produce the interference you see in the tail. Before co-locating anything, measure the LC job's slowdown under a bandwidth-heavy neighbour, budget memory explicitly, and make BE work cheap to throw away.</p></div>

You will try MPS on your own GPU in [Lab 3](../lab03-mps-and-gates/). Next, we look at how research systems make running BE work get out of the way faster.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://docs.nvidia.com/deploy/mps/when-to-use-mps.html">NVIDIA MPS: When to Use MPS</a> (NVIDIA): what MPS shares, its limits, and fault behaviour; read with the <a href="https://docs.nvidia.com/deploy/mps/latest/quick-start.html">quick start</a> and the <a href="https://docs.nvidia.com/deploy/mps/latest/appendix-environment-variables.html">environment variables appendix</a>.</li>
<li><span class="tag">Docs</span><a href="https://docs.nvidia.com/datacenter/tesla/mig-user-guide/latest/supported-gpus.html">MIG User Guide: Supported GPUs</a> (NVIDIA): which GPUs support MIG and how many instances each offers.</li>
<li><span class="tag">Paper</span><a href="https://www.cs.unc.edu/~jbakita/rtas24.pdf">Demystifying NVIDIA GPU Internals to Enable Reliable GPU Management</a> (Bakita and Anderson, RTAS 2024): how work is queued, dispatched and time-sliced inside NVIDIA GPUs; the reference for what the hardware actually does.</li>
</ul>
