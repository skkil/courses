---
course: "ml-systems"
week: 20
kind: "lesson"
order: 8
title: "Fetch or recompute: the break-even bandwidth"
minutes: 8
summary: "When KV does not fit in GPU memory, when is it faster to fetch it back from host memory, SSD or the network than to recompute it?"
covers:
  - "Deriving the break-even bandwidth BW = KV bytes per token × R_prefill"
  - "Comparing DRAM, NVMe and network tiers on the entry tier and an H100"
  - "How smaller KV per token and layer-by-layer overlap change the answer"
chapters:
  - { t: "0:00", title: "Drop and recompute, or keep it somewhere slower?" }
  - { t: "1:10", title: "Deriving the break-even bandwidth" }
  - { t: "2:50", title: "The table: five tiers, two GPUs" }
  - { t: "5:00", title: "Smaller KV per token moves every tier into profit" }
  - { t: "6:10", title: "Hiding the fetch layer by layer" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Fetching cached KV beats recomputing it when the tier's bandwidth exceeds KV bytes per token times the prefill rate."
  - "For an 8B model at 128 KiB per token the break-even is about 0.18 GB/s on the entry tier and about 3.9 GB/s on an H100."
  - "On a small GPU almost any tier beats recomputation; on an H100, 10 Gb Ethernet loses while host DRAM and RDMA win comfortably."
  - "Smaller KV per token (GQA, MLA, FP8 KV) lowers the break-even bandwidth proportionally."
  - "Engines overlap the fetch of layer l + 1's KV with the computation of layer l, hiding most of a fetch that is shorter than the compute."
---

[Lesson 20.7](../l07-eviction-hit-rate-curves/) showed that a workload's working set can be far larger than GPU memory. When a block must leave the GPU, the engine has two choices: drop it and recompute it on the next hit, or keep it in a slower, larger tier (CPU DRAM, local SSD, a remote store) and fetch it back. This lesson derives the one number that decides between them.

## Deriving the break-even bandwidth

Consider a prefix of h tokens whose KV is not on the GPU. Let s be the KV bytes per token, R_prefill the GPU's prefill rate in tokens per second, and BW the bandwidth of the tier that holds the KV.

1. Recomputing takes t_recompute = h / R_prefill.
2. Fetching moves h × s bytes, so it takes t_fetch = h × s / BW.
3. Fetching wins when t_fetch < t_recompute, that is h × s / BW < h / R_prefill.
4. The prefix length h cancels. Rearranging:

<div class="formula">fetch beats recompute when BW_tier &gt; KV bytes per token × R_prefill</div>

The right-hand side is the **break-even bandwidth**: the rate at which the GPU "produces" KV bytes when it recomputes. A tier is worth using only if it delivers KV faster than the GPU could make it.

Note what the derivation says. The break-even does not depend on prompt length, and it **rises with GPU speed**. The faster the GPU, the harder it is for a storage tier to beat it.

For an 8B model with 128 KiB (131,072 bytes) of KV per token:

- Entry tier, R_prefill ≈ 1,400 tokens/s (estimate): 131,072 × 1,400 ≈ **0.18 GB/s**.
- Cloud tier, H100, R_prefill ≈ 30,000 tokens/s (estimate): 131,072 × 30,000 ≈ **3.9 GB/s**.

<div class="keyidea">Fetching KV from a slower tier pays exactly when the tier delivers bytes faster than the GPU could recompute them, BW &gt; KV bytes per token × R_prefill, so the faster the GPU, the faster a tier must be to help.</div>

## Five tiers, two GPUs

Take a concrete hit: 4,000 tokens of the same 8B model's KV, which is 4,000 × 128 KiB = 500 MiB. The bandwidths are typical sustained values (estimates).

| Fetch 4,000 tokens of 8B KV (500 MiB) from | Bandwidth (estimate) | Time | Entry tier recompute (1,400 tok/s) | H100 recompute (30,000 tok/s) |
|---|---|---|---|---|
| Host DRAM over PCIe 4.0 x8 (entry) | 12 GB/s | 44 ms | 2.9 s | n/a |
| Host DRAM over PCIe Gen5 x16 (H100) | 50 GB/s | 10 ms | n/a | 133 ms |
| Local NVMe SSD | 5 GB/s | 105 ms | 2.9 s | 133 ms |
| Network, 100 Gb/s RDMA | 12.5 GB/s | 42 ms | 2.9 s | 133 ms |
| Network, 10 Gb/s Ethernet | 1.25 GB/s | 420 ms | 2.9 s | 133 ms |

Read it against the break-even numbers.

- **Entry tier (0.18 GB/s).** Every tier in the table is faster than 0.18 GB/s, so every tier beats recomputation, even 10 Gb Ethernet (420 ms against 2.9 s). On a small GPU, keeping KV anywhere is better than dropping it.
- **H100 (3.9 GB/s).** Host DRAM (10 ms), RDMA (42 ms) and NVMe (105 ms) all beat the 133 ms recompute, NVMe only narrowly. 10 Gb Ethernet at 1.25 GB/s is below the break-even and loses: 420 ms against 133 ms.

The time column only counts transfer. Real fetches add software overhead, contention with other traffic on the same link, and lookup latency in a remote store, which shrinks the margin of the narrow wins first.

## Smaller KV per token moves every tier into profit

The break-even bandwidth is proportional to s, the KV bytes per token. Anything that shrinks s lowers the bar for every tier:

- **GQA** (grouped-query attention, fewer KV heads than query heads) and **MLA** (multi-head latent attention, which stores a compressed latent) cut s at training time ([Week 5](../../w05/)).
- **FP8 KV** halves s at serving time. For the same 8B model on an H100 the break-even falls from 3.9 GB/s to about 2.0 GB/s.

Not every tier crosses over: at 64 KiB per token, the 4,000-token fetch over 10 Gb Ethernet is 250 MiB, about 210 ms, still slower than the 133 ms recompute. But NVMe's narrow win becomes comfortable. [Lesson 20.9](../l09-tiered-kv-systems/) surveys these compression options.

## Hiding the fetch layer by layer

Real systems do not fetch all of a prefix's KV and then start computing. They pipeline across layers: while layer l computes the new tokens' attention, layer l + 1's cached KV is already in flight. The new tokens need layer l + 1's cached KV only when they reach layer l + 1.

With this overlap, TTFT is roughly the larger of the fetch time and the compute time for the new tokens, plus one layer's share, instead of their sum. A fetch shorter than the compute is almost entirely hidden. A fetch longer than the compute (a slow tier, or a very short new suffix) still shows, which is one more reason the break-even bandwidth is a lower bound on what a tier needs, not a target.

Knowing when a tier pays, we can look at the systems that build such tiers, and at compression, which multiplies every number in this table.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><b>Cost-Efficient Large Language Model Serving for Multi-turn Conversations with CachedAttention</b> (Gao et al., USENIX ATC 2024): keeping conversation KV in host memory and disk between turns.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2510.09665">LMCache: An Efficient KV Cache Layer for Enterprise-Scale LLM Inference</a> (LMCache team, arXiv 2025): an engine-independent KV layer; read the observations on truncation and hit rates.</li>
</ul>
