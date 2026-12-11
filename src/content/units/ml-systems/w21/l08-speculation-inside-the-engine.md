---
course: "ml-systems"
week: 21
kind: "lesson"
order: 8
title: "Speculation inside the engine: overheads and plumbing"
minutes: 8
summary: "Where does the three-parameter model go wrong, and what must a real engine do for KV memory, scheduling, sampling and kernel launches to make speculation work?"
covers:
  - "Name three ways the simple speedup model misestimates real systems"
  - "Walk through one speculative round inside a paged-KV engine"
  - "Explain why CUDA graphs and GPU rejection sampling decide whether c is small"
  - "Find the speculation code in vLLM, SGLang and llama.cpp"
chapters:
  - { t: "0:00", title: "The hook: a 0.6B draft that costs more than its size suggests" }
  - { t: "1:00", title: "Where the three-parameter model is wrong" }
  - { t: "2:50", title: "One speculative round, step by step" }
  - { t: "5:10", title: "Sampling on the GPU and CUDA graphs" }
  - { t: "6:20", title: "Where the code lives" }
  - { t: "7:10", title: "Recap" }
recap:
  - "Acceptances are positively correlated in real text, so the independence assumption misestimates long runs and sudden drops after topic shifts."
  - "Verification costs one step only while the verify batch stays below the compute knee, and real engines pay fixed per-round overheads (draft launches, rejection sampler, KV rollback, scheduler bookkeeping) that the model ignores."
  - "With paged KV, the engine allocates slots for speculative tokens before the verify step and truncates the block table afterwards; trees also need the accepted path compacted."
  - "Speculative tokens count against the per-step token budget, the rejection sampler runs as GPU kernels, and capturing draft and verify steps in CUDA graphs is what keeps c small for small heads."
  - "In vLLM, look under vllm/v1/spec_decode/ and vllm/v1/sample/; in SGLang under python/sglang/srt/speculative/; in llama.cpp in common/speculative.cpp, at the commit you pinned."
---

[Lesson 7](../l07-token-trees/) priced trees with a clean model: verification costs one memory-bound step until the knee. Real engines are messier. A typical surprise: a 0.6B draft beside a 4B target has a weight-bytes ratio of about 0.26 (an estimate from parameter counts at Q8_0 and Q4_K_M), yet its measured relative cost c is often well above that. This lesson explains why, by first listing where the model is wrong and then walking through what the engine actually does in one round.

## Where the three-parameter model is wrong

The model of [Lesson 4](../l04-the-speedup-model/) makes three simplifications.

**Acceptances are not independent.** In real text they are positively correlated. A predictable stretch of code is predictable for many tokens, and acceptance drops sharply after a topic shift. A single α therefore underestimates long accepted runs in easy stretches and overestimates them right after a change.

**Verification is not always one step.** "Verification costs T" holds only while the verify batch stays in the memory-bound regime. Once it crosses the compute knee, every extra token costs real time. Lesson 9 is about exactly this.

**Fixed per-round overheads are missing.** Real engines pay costs per round that do not scale with the draft's size:

- an extra kernel launch sequence or graph replay for the draft,
- the rejection sampler,
- KV rollback,
- scheduler bookkeeping.

On small models these overheads can be comparable to T itself. That is why measured c for a 0.6B draft next to a 4B target is often well above the bytes ratio. The lab measures c directly.

<div class="keyidea">The draft's true cost is not its size but everything a round adds to the engine: launches, sampling, KV bookkeeping and scheduling. Small models make these fixed costs visible, which is why engineering, not the algorithm, often decides whether c is small.</div>

## One speculative round, step by step

Speculation touches every part of the engine from [Week 19](../../w19/) (continuous batching and the engine step) and [Week 20](../../w20/) (paged KV blocks). One round for one request, in order:

1. **Schedule.** The scheduler reserves token budget for the speculative tokens in this step. It must also decide whether chunked prefills and speculative decodes share a step. In vLLM v1 the speculative tokens count against the per-step token budget like any other scheduled token.
2. **Draft.** The proposer produces γ tokens (or a tree of N nodes): a draft model, a head, or a CPU lookup.
3. **Allocate KV.** The verify step will write KV for all candidate positions. With paged KV, the engine allocates slots for the speculative tokens before the step, possibly opening a new block.
4. **Verify.** One target forward pass over the candidate positions produces p at every position.
5. **Accept.** The rejection sampler compares p and q position by position ([Lesson 2](../l02-the-acceptance-rule/)) and returns the accepted prefix plus one corrected or bonus token.
6. **Roll back.** Rejected positions must be freed or overwritten: the engine truncates the block table to the accepted length. With trees it must also compact the accepted path into contiguous positions, because sibling branches were interleaved in the flattened order.
7. **Commit and stream.** Accepted tokens are appended to the sequence and streamed to the client.

How much memory does rollback waste? Take an 8B model with about 144 KiB of BF16 KV per token ([Week 5](../../w05/)), a chain with γ = 4 and α = 0.7. The verify step writes KV for γ + 1 = 5 positions per request. It keeps 1 + (0.7 + 0.49 + 0.343 + 0.240) ≈ 2.77 of them on average and discards about 2.23, about 321 KiB per request per round. At 64 concurrent requests that is about 21 MB of discarded writes per round, against 16 GB of weights read. The bytes are negligible; the cost is the allocation and truncation bookkeeping on every round.

## Sampling on the GPU and CUDA graphs

**Sampling on the GPU.** The rejection sampler needs both p and q at every verified position. Doing this on the host would ship full-vocabulary probability tensors across PCIe every step. So engines run it as GPU kernels; FlashInfer provides sampling primitives used for this.

**CUDA graphs.** The draft loop is many small kernel launches, and for a one-layer head the launch overhead can exceed the compute. Capturing the draft and verify steps in CUDA graphs ([Week 17](../../w17/)) replays them with one launch each. For small heads, that is the difference between a small c and a disappointing one.

## Where the code lives

| Engine | Where to read |
|---|---|
| vLLM | <code>vllm/v1/spec_decode/</code> (proposers for EAGLE, n-gram and others); rejection sampler under <code>vllm/v1/sample/</code> |
| SGLang | <code>python/sglang/srt/speculative/</code> (an EAGLE worker integrated with a radix-cache scheduler) |
| llama.cpp | <code>common/speculative.cpp</code> (common speculation logic) |

Module names move between releases. Open the tree at the commit you pinned before reading, and map each file to the numbered steps above.

## Go deeper

<ul class="reads">
<li><span class="tag">Blog</span><a href="https://www.aleksagordic.com/blog/vllm">Inside vLLM: Anatomy of a High-Throughput LLM Inference System</a> (Gordić, 2025): walks through the vLLM v1 engine, including where speculative decoding plugs into scheduling and sampling.</li>
<li><span class="tag">Code</span><a href="https://github.com/flashinfer-ai/flashinfer">FlashInfer</a> (FlashInfer team): attention and sampling kernels used by vLLM and SGLang, including the sampling primitives that GPU rejection sampling builds on.</li>
<li><span class="tag">Code</span><a href="https://github.com/sgl-project/sglang">SGLang</a> (SGLang team): read <code>python/sglang/srt/speculative/</code> for an EAGLE worker integrated with a radix-cache scheduler.</li>
</ul>

One simplification remains, and it is the one that decides whether speculation pays in production: the knee. The next lesson adds concurrency to the model and finds where speculation stops helping.
