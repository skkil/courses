---
course: "ml-systems"
week: 22
kind: "lesson"
order: 13
title: "The research frontier of long-context serving"
minutes: 7
summary: "Which long-context serving results are settled, which are still argued about, and which problems are open for research?"
covers:
  - "Five settled results you can build on"
  - "The two live debates: post-hoc eviction and how sparse a model can be"
  - "Four open problems and how they connect to the course research track"
chapters:
  - { t: "0:00", title: "Settled: what you can rely on" }
  - { t: "1:40", title: "Contested: eviction in serving, and hybrid depth" }
  - { t: "3:30", title: "Open: compression, detection, scheduling, hybrids" }
  - { t: "6:00", title: "Recap and the way to the lab" }
recap:
  - "Settled: attention sinks must be kept by any window cache, GQA and FP8 KV are safe defaults, split-K decode kernels are necessary, context parallelism is exact and scales for long prefills, and needle tests alone prove little."
  - "Contested: whether post-hoc eviction has a future in serving, given its multi-turn failures, and how few full-attention layers a hybrid can keep before retrieval fails."
  - "Open: compression that survives the next question with a measurable bound, and online signals that tell the engine it compressed too far for this request."
  - "Open: scheduling long gang-scheduled requests next to short ones under SLOs, and prefix caching, speculation and preemption for hybrid models with recurrent state."
---

[Lesson 22.12](../l12-long-and-short-together/) turned the week into operational rules. This last lesson sorts the research by how sure we are. It is a map for reading new papers: when a paper claims a result, you should know whether it contradicts something settled, takes a side in a live debate, or attacks an open problem.

## Settled

These results are well replicated, and you can build on them without re-checking every time.

- **Attention sinks exist** and must be kept by any window-based cache ([Lesson 22.6](../l06-sinks-and-heavy-hitters/)).
- **GQA and FP8 KV are safe defaults.** Both save memory without depending on the question, and both are in production everywhere ([Lessons 22.4](../l04-gqa-mla-and-windows/) and [22.8](../l08-quantisation-and-sparse-reads/)).
- **Flash-decoding-style split-K kernels are necessary** for long-context decode; without them one long sequence leaves most of the GPU idle ([Lesson 22.3](../l03-entry-tier-and-flash-decoding/)).
- **Ring and all-to-all context parallelism are exact** and scale near-linearly for long prefills when blocks are large enough ([Lesson 22.9](../l09-ring-attention/)).
- **Needle tests alone are not evidence** of long-context ability ([Lesson 22.11](../l11-evaluating-long-context/)).

## Contested

Two debates are live, with good evidence on both sides.

**Does post-hoc eviction have a future in serving?** Single-turn benchmarks show large savings at small loss. SCBench shows degradation under multi-turn reuse ([Lesson 22.7](../l07-query-aware-eviction/)). Query-agnostic designs look safer: DuoAttention's static heads, quantisation, and page selection without deletion.

The case for eviction is that its savings are orders of magnitude larger; the case against is that servers cache and reuse exactly the long contexts it compresses. Your lab gives you a small, honest data point.

**How sparse can a model be?** This debate is architectural. How few full-attention layers can a hybrid keep before retrieval-heavy tasks fail? And will trained sparse attention (NSA and its successors) make post-hoc methods obsolete, by teaching the model what it can skip? If it does, much of the eviction literature becomes a bridge for older checkpoints.

<div class="keyidea">The settled results are about exact methods and safe constant-factor savings; everything that promises large savings by discarding information is either contested or open, because nobody yet knows how to bound what a later question loses.</div>

## Open

Four problems have no satisfying answer today. Each is a research opportunity, and the first two are written up as open problems on the week page.

1. **Serving-aware compression.** A KV representation that is compressed for capacity but preserves what any future question might need, with a measurable guarantee. Nothing today gives a bound on what is lost. Combining a safe base (quantised full cache) with a small, high-precision selected subset is one starting point.
2. **Online detection.** Signals available at serving time that could tell the engine it compressed too aggressively for this request. Candidates: attention entropy, retrieval-head activity, or disagreement between a compressed and a full path on a sampled fraction of requests. The lab's mask-based eviction makes the first experiment cheap, because the full attention is still computable.
3. **Scheduling gang jobs.** Long requests need several GPUs for prefill and many GPUs' bandwidth for decode, mixed with short requests, under SLOs. LoongServe and Mooncake address parts. A fleet-level treatment with real context-length distributions is open, and it connects to the course research track's Direction B (fleet-level placement with a calibrated simulator and public traces; see the [Research tab](../../research/)).
4. **Hybrid-model serving.** Prefix caching, speculative decoding and preemption for models whose per-layer state is a mix of paged KV and fixed-size recurrent state ([Lesson 22.5](../l05-serving-hybrid-models/)).

When you read a new long-context paper, ask three questions from this lesson. Does it keep O(n) memory or not? Was it tested with a second question on the same cached context? And does it report quality next to TTFT, TPOT and KV bytes?

Those three answers tell you most of what you need to know about whether it will survive contact with a real server.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2412.10319">SCBench: A KV Cache-Centric Analysis of Long-Context Methods</a> (Li et al., ICLR 2025): evaluates long-context methods under shared context and multi-turn reuse; read the findings on sub-O(n) memory methods before deploying any eviction.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2502.11089v2">Native Sparse Attention: Hardware-Aligned and Natively Trainable Sparse Attention</a> (Yuan et al., ACL 2025): trained hierarchical sparsity combining compressed and selected tokens.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2404.09526">LoongServe: Efficiently Serving Long-Context Large Language Models with Elastic Sequence Parallelism</a> (Wu et al., SOSP 2024): changing the degree of sequence parallelism per request and phase.</li>
</ul>

The research questions this week leaves open are on the week page: read the [open problems](../#open-problems) and note your own ideas there. Then move on to the lab, where you measure the cost curves on your own tier and reproduce the next-question failure in miniature.
