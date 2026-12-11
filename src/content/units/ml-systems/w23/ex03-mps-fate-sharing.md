---
course: "ml-systems"
week: 23
kind: "exercise"
order: 3
title: "Critique an MPS plan for a safety-relevant policy"
minutes: 8
summary: "A robot-fleet operator wants to run a safety-relevant policy and an LLM summariser as two MPS clients on one GPU; find three failure modes and propose a configuration that keeps most of the saving."
covers:
  - "Fault, priority and memory failure modes of MPS"
  - "Choosing between MIG, MPS and in-process gating for mixed criticality"
chapters:
  - { t: "0:00", title: "The proposal" }
  - { t: "1:00", title: "Failure mode 1: shared fate" }
  - { t: "2:30", title: "Failure modes 2 and 3: priority and memory" }
  - { t: "4:30", title: "A better configuration, with and without MIG" }
  - { t: "6:50", title: "Checking the answer against the menu" }
---

## The problem

A robot-fleet operator proposes to save cost by running two processes as MPS clients on one data-centre GPU:

| Client | Role | MPS setting |
|---|---|---|
| Policy | safety-relevant control, hard deadline | `CUDA_MPS_ACTIVE_THREAD_PERCENTAGE=100` |
| LLM summariser | best-effort text generation | `CUDA_MPS_ACTIVE_THREAD_PERCENTAGE=40` |

Using what [Lesson 23.4](../l04-mps-mig-green-contexts/) says MPS does and does not guarantee:

- list **three failure modes** of this plan, each with the mechanism behind it;
- propose a **configuration** that keeps most of the cost saving, for a GPU with MIG and for one without.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Walk down the columns of the Lesson 23.4 table for the MPS row: priority, preemption, memory isolation, fault isolation.</p></details>

<details class="qz"><summary>Hint 2</summary><p>A thread-percentage cap limits SMs. Ask what else the LLM's decode steps consume, and what its KV cache does to device memory over time.</p></details>

<details class="qz"><summary>Hint 3</summary><p>MIG is the only mechanism with separate fault domains and bandwidth isolation. Without MIG, the next best thing gives up fault isolation but gains priority and preemption by gating.</p></details>

## Worked solution

The failure modes, one per guarantee that MPS lacks:

1. **Shared fate on faults.** A fatal fault in the LLM client (an out-of-bounds access in a custom kernel, an illegal instruction) is reported to every client of that GPU, including the policy. The MPS server must recover before any work resumes. A bug in best-effort code can therefore stop the safety-relevant controller.
2. **No preemption, hint-only priority, and no bandwidth cap.** MPS clients run concurrently without preemption, and client priorities are hints, not guarantees of execution order. If the LLM submits long kernels, the policy waits for SMs. The 40% cap limits threads (SMs), not DRAM bandwidth, so a decode-heavy LLM, which is bandwidth-bound, still slows the policy even when SMs are free ([Exercise 6](../ex06-bandwidth-interference/) quantifies this).
3. **Unbounded memory growth.** Without `CUDA_MPS_PINNED_DEVICE_MEM_LIMIT`, the LLM's KV cache can grow until device memory is exhausted. The policy's next allocation (a new buffer, a larger input) then fails, which for a controller is as bad as a crash.

A better configuration:

1. **With MIG.** Put the policy in its own MIG instance. It then has dedicated SMs, L2, memory controllers and DRAM, and a separate fault domain. Run the LLM (and any other best-effort work) in the remaining instance, using MPS or engine-level co-serving only among best-effort jobs. The cost saving survives because the policy instance can be small (a fraction of the GPU), and the rest of the GPU is used by best-effort work.
2. **Without MIG.** Keep both in one process: the policy on a high-priority stream, the LLM on a low-priority stream, behind a gate on best-effort submission (the yield or slack gate of [Lab 3](../lab03-mps-and-gates/)), with a hard memory reservation for the policy made at start-up. You accept shared fate (one process), but gain real priority and preemption-by-gating, and memory can no longer be taken from the policy.
3. **In either case,** cap the LLM's KV memory explicitly, and measure the policy's slowdown with a bandwidth-heavy LLM decode running before going to production.

Check against the menu. The one-line summary of Lesson 23.4 reads: "MPS runs together but not fairly; MIG isolates but cannot move." The plan relied on MPS for exactly what it does not provide (isolation and priority). The fix uses MIG for isolation where available, and in-process gating for priority where it is not.

## Takeaway

Match each guarantee you need to the mechanism that actually provides it: fault and bandwidth isolation only from MIG, priority with preemption only from gating or a research system, and memory safety only from an explicit cap. A cost saving that depends on a hint is not a guarantee.
