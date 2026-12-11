---
course: "ml-systems"
week: 20
kind: "exercise"
order: 4
title: "Should an entry-tier server add a host-memory KV tier?"
minutes: 9
summary: "Estimate whether 16 GB of host RAM holds a multi-turn working set, how much time to first token a host-tier hit saves for a returning session, and what the tier costs."
covers:
  - "Sizing a host KV tier against a working set"
  - "Comparing fetch time with recompute time"
  - "Naming the operational costs of a tier"
chapters:
  - { t: "0:00", title: "The question: is a host tier worth it here?" }
  - { t: "1:00", title: "Does the working set fit?" }
  - { t: "3:00", title: "Fetch versus recompute for one returning session" }
  - { t: "5:30", title: "The costs: memory, PCIe, failure modes" }
  - { t: "7:30", title: "Sanity check with the break-even bandwidth" }
---

## The problem

This exercise practises [Lesson 20.8](../l08-fetch-or-recompute/) and [Lesson 20.9](../l09-tiered-kv-systems/).

An entry-tier GPU serves an 8B model at 4.9 bits per weight. The host machine has 32 GB of RAM, of which 16 GB could hold KV, connected to the GPU over a link that sustains 12 GB/s. Multi-turn sessions have a working set of about 100,000 tokens.

| Given | Value |
|---|---|
| KV per token | 128 KiB = 131,072 bytes |
| R_prefill on the GPU | 1,400 tokens/s (estimate) |
| GPU KV capacity | about 16,000 tokens |
| Host RAM available for KV | 16 GB |
| Host-to-GPU bandwidth | 12 GB/s sustained |
| Working set of sessions | about 100,000 tokens |
| Returning session's history | 5,000 tokens |

<div class="formula">t_fetch = bytes / BW, &nbsp; t_recompute = tokens / R_prefill</div>

Estimate the TTFT benefit of a host tier for a returning session with 5,000 tokens of history, and name two costs of adding the tier.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Start by checking capacity: how many tokens of KV fit in 16 GB, and how does that compare with the GPU's 16,000 tokens and the 100,000-token working set?</p></details>
<details class="qz"><summary>Hint 2</summary><p>Compute the bytes of 5,000 tokens of KV, then the time to move them at 12 GB/s, and compare with recomputing 5,000 tokens at 1,400 tokens/s.</p></details>
<details class="qz"><summary>Hint 3</summary><p>For costs, think about who else wants the host memory and the PCIe link, and what happens when the tier is slow or full.</p></details>

## Worked solution

1. **Capacity.** 16 GB / 131,072 B per token = 16 × 10⁹ / 131,072 ≈ **122,000 tokens** (131,072 tokens if the 16 is GiB). Either way this exceeds the 100,000-token working set, while the GPU holds only about 16,000 tokens. So most returning sessions would miss on the GPU but hit in the host tier.
2. **Bytes to fetch.** 5,000 tokens × 131,072 B = 655,360,000 B = **625 MiB**.
3. **Fetch time.** 655,360,000 B / 12 × 10⁹ B/s ≈ **55 ms**.
4. **Recompute time.** 5,000 tokens / 1,400 tokens/s ≈ **3.6 s**.
5. **TTFT benefit.** For returning sessions whose history is in the host tier, TTFT drops from about **3.6 s to well under 0.1 s** (55 ms of transfer, partly overlapped with the new tokens' prefill, plus the new tokens themselves). The GPU time saved, about 3.5 s per returning session, goes to other requests.
6. **Costs.** Any two of these, with the reasoning:
   - **Host memory.** Half of a 32 GB machine is no longer available to the operating system and other processes; memory pressure there causes swapping that hurts everything.
   - **PCIe bandwidth.** The link is shared with anything else that uses it. Weight offload from [Week 14](../../w14/) would compete directly, and a busy link stretches the 55 ms.
   - **Complexity and a new failure mode.** The engine needs a tier manager, and a slow or full host tier must degrade to recomputation, not stall the request.

**Sanity check.** The break-even bandwidth on this tier is 131,072 B × 1,400 tokens/s ≈ 0.18 GB/s. The link's 12 GB/s is about 65 times above it, so the fetch should be about 65 times faster than recomputation: 3.6 s / 55 ms ≈ 65. Both methods agree. Note also that **without** the tier the working set misses almost entirely: 16,000 GPU tokens cover only about 16 percent of 100,000.

## Takeaway

On a small GPU almost any memory tier beats recomputation by a wide margin, so the question is not whether a host tier pays but what it displaces: memory and link bandwidth that other parts of the system also need.
