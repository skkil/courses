---
course: "ml-systems"
week: 19
kind: "lesson"
order: 6
title: "Preemption: recompute or swap"
minutes: 8
summary: "When the KV cache overflows and a request must be pushed out, is it cheaper to throw its cache away and recompute it, or to copy it to host memory and back?"
covers:
  - "Why a batch that fit at admission can overflow later"
  - "The break-even link bandwidth between swap and recompute"
  - "Swap and recompute costs on the entry and cloud tiers"
  - "Why vLLM recomputes anyway, and what prefix caching changes"
chapters:
  - { t: "0:00", title: "A batch that fit now overflows 200 steps later" }
  - { t: "1:10", title: "Two ways out: recompute and swap" }
  - { t: "2:20", title: "Deriving the break-even bandwidth" }
  - { t: "4:00", title: "Numbers on the entry and cloud tiers" }
  - { t: "5:30", title: "Why vLLM recomputes anyway" }
  - { t: "7:10", title: "Recap" }
recap:
  - "Each decoding request's KV cache grows by one token per step, so an engine must sometimes preempt a running request to free memory."
  - "Recompute frees the victim's KV and later prefills its prompt and generated tokens again; swap copies the KV to host memory and back."
  - "Counting both copies, swap is cheaper on time alone when the link bandwidth exceeds 2 × KV bytes per token × R_prefill, which holds on every course tier."
  - "vLLM V1 recomputes anyway because it is simpler, leaves PCIe to offloading, composes with chunked prefill, and with prefix caching often becomes a cache hit."
  - "Frequent preemption is a symptom of a wrong admission policy, not a cost to optimise."
---

[Lesson 19.4](../l04-vllm-v1-scheduler/) showed vLLM picking a victim when it cannot allocate KV blocks, and [Lesson 19.5](../l05-sglang-scheduler/) showed SGLang retracting requests. Both are **preemption**: stopping a running request and taking its memory. This lesson asks what that costs and which of the two possible mechanisms is cheaper. The arithmetic gives a clear answer, and then the real engines choose the other one, for good reasons.

## Why a batch that fit can overflow

Admission happens when a request starts, but memory use keeps changing. Every decoding request adds one token to its KV cache at every step. A batch of 12 requests that used 14,000 of 16,000 KV tokens at admission adds 12 tokens per step; after 167 steps it has used the remaining 2,000 and the next step cannot allocate. Since nobody knows in advance how long the answers will be, an engine that admits work efficiently will sometimes have to push a running request out.

Two mechanisms exist.

- **Recompute.** Free the victim's KV blocks now. When the request resumes, prefill its prompt plus every token it has generated so far, as if it were a new, longer prompt.
- **Swap.** Copy the victim's KV blocks to host (CPU) memory over the PCIe link. When it resumes, copy them back and continue decoding.

## Deriving the break-even bandwidth

Let the victim have n tokens of context, let b be the KV bytes per token, R_prefill the prefill throughput, and BW_link the bandwidth of the host link.

1. **Recompute cost.** Prefilling n tokens takes n / R_prefill seconds of GPU time.
2. **Swap cost.** The cache is n × b bytes. It crosses the link twice, out and back, so it takes 2 × n × b / BW_link seconds.
3. **Compare.** Swap is cheaper when 2 n b / BW_link < n / R_prefill. The n cancels:

<div class="formula">swap is cheaper when BW_link &gt; 2 × b × R_prefill (or b × R_prefill if the copy out overlaps with other work)</div>

The break-even does not depend on the victim's length. It compares two rates: how fast the link moves cache bytes, and how fast the GPU can regenerate them.

For **b**, use the model's shape. An 8B model of the Llama 3 shape has 32 layers, 8 KV heads of dimension 128, keys and values, at 2 bytes each in FP16: 32 × 8 × 128 × 2 × 2 = 131,072 bytes = **128 KiB per token**.

## Numbers on the entry and cloud tiers

**Entry tier** (8B model, R_prefill ≈ 1,400 tokens/s as estimated in [Lesson 19.3](../l03-chunked-prefill/), PCIe 4.0 x8 at about 12 GB/s in practice, an estimate):

1. Break-even: 2 × 131,072 B × 1,400 /s ≈ 0.37 GB/s. The link offers about 12 GB/s, more than 30 times that.
2. A 2,000-token victim: recompute takes 2,000 / 1,400 ≈ 1.4 s of GPU time.
3. Swap moves 2,000 × 131,072 B ≈ 262 MB each way, 524 MB in total, which takes 524 MB / 12 GB/s ≈ 44 ms.

**Cloud tier** (H100, R_prefill ≈ 30,000 tokens/s, an estimate; a PCIe Gen5 x16 host link at about 50 GB/s, an estimate):

1. Break-even: 2 × 131,072 B × 30,000 /s ≈ 7.9 GB/s, still well below the link.
2. The same victim: recompute takes 2,000 / 30,000 ≈ 67 ms; swap takes 524 MB / 50 GB/s ≈ 10 ms.

On bandwidth alone, swap wins on both tiers: by about 30 times on the entry tier and about 6 times on the H100. A faster GPU narrows the gap because it regenerates KV faster, but not enough to flip it.

## Why vLLM recomputes anyway

Yet vLLM V1 preempts by recomputation. Its optimisation guide calls recompute the default and, when preemptions are frequent, recommends raising `gpu_memory_utilization` or lowering `max_num_seqs` or `max_num_batched_tokens`. The reasons are systemic rather than arithmetic:

1. **Simplicity.** Recompute needs no host memory pool, no copy streams and no bookkeeping of where each block lives.
2. **No fight over the link.** Weight offloading ([Week 14](../../w14/)) and KV offloading ([Week 20](../../w20/)) already use PCIe; swap traffic would compete with them.
3. **It composes.** A resumed request is just a request with more tokens to compute, so chunked prefill spreads its recomputation over several steps like any other prompt ([Lesson 19.4](../l04-vllm-v1-scheduler/)).
4. **Prefix caching makes it cheap.** With prefix caching on, the victim's blocks are released into the cache's free queue rather than erased. If nothing evicts them before the request resumes, the prefix lookup finds them, and "recompute" becomes a prefix-cache hit that costs almost nothing.

Point 4 changes the comparison from a fixed cost to an expected cost. If a fraction p of the victim's blocks survive until it resumes, the expected recompute time is (1 − p) × n / R_prefill. [Exercise 19.3](../ex03-recompute-swap-prefix-cache/) works this out for a 6,000-token context on the H100.

<div class="keyidea">Swap is usually cheaper per preemption, but recompute is simpler, leaves the host link free and often turns into a prefix-cache hit. More importantly, preemption should be rare: if it is frequent, the admission policy is wrong, and no preemption mechanism will fix that.</div>

That last point connects back to [Lesson 19.5](../l05-sglang-scheduler/). Preemption is the price of optimistic admission. An engine that admits too much pays it constantly, and the lost work shows up as TTFT spikes and long inter-token gaps for the victims. The simulator in [Lab 19.2](../lab02-build-scheduler-simulator/) preempts by recompute and counts preemptions, so you will see when they start.

Preemption decides who leaves when memory runs out. The next lesson asks the broader question: when many requests compete, in what order should the engine serve them?

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://github.com/vllm-project/vllm/blob/main/docs/configuration/optimization.md">vLLM: Optimization and Tuning</a> (vLLM docs): preemption by recompute, chunked prefill's decode-first policy and how to set the token budget.</li>
<li><span class="tag">Paper</span><a href="https://www.usenix.org/conference/osdi24/presentation/sun-biao">Llumnix: Dynamic Scheduling for Large Language Model Serving</a> (Sun et al., OSDI 2024): live migration of requests between instances for load balance and fewer preemptions.</li>
</ul>
