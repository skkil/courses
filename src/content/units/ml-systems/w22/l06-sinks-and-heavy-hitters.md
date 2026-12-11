---
course: "ml-systems"
week: 22
kind: "lesson"
order: 6
title: "Eviction basics: attention sinks and heavy hitters"
minutes: 8
summary: "Why does a plain sliding window over the KV cache break a model, how do attention sinks fix it, and what do heavy-hitter policies add?"
covers:
  - "What KV eviction is and why it is both attractive and dangerous"
  - "The attention-sink mechanism and the sink-plus-window cache of StreamingLLM"
  - "How H2O scores tokens by accumulated attention, and its two systems problems"
chapters:
  - { t: "0:00", title: "Eviction: drop KV entries from a trained model" }
  - { t: "1:10", title: "The surprise: a plain window collapses" }
  - { t: "2:40", title: "Attention sinks and why softmax needs them" }
  - { t: "4:30", title: "StreamingLLM: fluency, not memory" }
  - { t: "5:30", title: "Heavy hitters (H2O) and why fused kernels resist them" }
  - { t: "7:20", title: "Recap" }
recap:
  - "KV eviction decides which cached tokens to discard; it works on any trained model without retraining, and it is approximate."
  - "Models learn to park excess attention on the first few tokens, the attention sinks; evicting them distorts every attention distribution and quality collapses."
  - "StreamingLLM keeps the KV of the first four tokens plus a recent window, which gives stable fluency over millions of tokens but forgets everything outside the window."
  - "H2O keeps recent tokens plus heavy hitters with large accumulated attention; it needs attention scores that fused FlashAttention kernels do not produce, and its scores favour what mattered in the past."
---

Lessons [22.4](../l04-gqa-mla-and-windows/) and [22.5](../l05-serving-hybrid-models/) shrank the cache by changing the model. Most deployed checkpoints were not trained that way. This lesson starts the second family of answers: deciding, after or during prefill, which cached tokens to throw away. We begin with the simplest policy, see why it fails in a surprising way, and fix it.

## Eviction: attractive and dangerous

KV eviction decides which cached tokens to discard, so that the cache holds a budget of B entries instead of n. It applies to any trained model without retraining, which is why it attracts so much research. It is also approximate: the model was trained to see every earlier token, and an evicted token is gone for every later step. That is why it is dangerous.

The potential saving is large. Suppose Qwen3-8B keeps a fixed budget of 2,048 tokens per request:

- KV per request becomes 2,048 × 147,456 B = 0.30 GB, whatever the context length.
- At 128K tokens that is 64 times less than the full 19.3 GB, far beyond the 2x to 8x that quantisation can give ([Lesson 22.8](../l08-quantisation-and-sparse-reads/)).

The whole question is which 2,048 tokens to keep.

## The surprise: a plain window collapses

The obvious policy is a sliding window over the KV: keep the most recent w tokens, drop everything older. Xiao et al. tried exactly this with models trained with full attention. Quality held while the context fit in the window, then collapsed as soon as the very first tokens were evicted, even though those tokens carry little meaning ("The", a system-prompt header).

## Attention sinks

The explanation lies in softmax. Attention weights for a query are a softmax over the scores of all visible keys, so they must sum to 1. When no key is really relevant, the head still has to put its probability mass somewhere.

Trained models learn a convenient habit: they dump that excess attention on the first few tokens, which every later token can see. These tokens act as **attention sinks**. Their values contribute little to the output, but their keys absorb probability mass that would otherwise be spread over other tokens.

Evict the sinks and the mass must go elsewhere. Every attention distribution in every layer shifts, and the hidden states drift away from anything the model saw in training. Perplexity explodes.

<div class="keyidea">Softmax must place its probability mass somewhere, and trained models park the excess on the first tokens. Any window-based cache must keep those attention sinks, or every attention distribution breaks.</div>

## StreamingLLM: sinks plus a window

StreamingLLM's fix is small: keep the KV of the first four tokens plus a recent window. The cache size is then fixed (4 + w entries), and attention distributions keep their sink.

1. Prefill or decode as usual, appending KV entries.
2. When the cache exceeds 4 + w entries, drop the oldest entry after the four sinks.
3. Assign positions by place in the cache rather than in the original text, so rotary position embeddings never see distances the model was not trained on.

The authors show stable language modelling on Llama-2, MPT, Falcon and Pythia over 4 million tokens and more, and up to 22.2x speedup over a sliding window that recomputes the KV of the window at every step.

Be precise about what this buys. StreamingLLM gives stable fluency, not long memory.

A fact that left the window is gone; ask about it later and the model cannot answer. For a chatbot that runs for hours, that is fine. For a question about page 3 of a 200-page document, it is useless. The lab's <code>sink</code> policy is exactly this cache ([Lab 22.3](../lab03-eviction-harness/)).

## Heavy hitters (H2O)

To remember old but important tokens, a policy needs a notion of importance. H2O (Zhang et al., NeurIPS 2023) uses accumulated attention: a token that has received a lot of attention so far is a "heavy hitter".

1. Keep a running sum, per cached token, of the attention it receives at every decode step.
2. The cache holds a mix of the most recent tokens and the heavy hitters with the largest sums.
3. When the cache is full, greedily evict the non-recent token with the smallest sum.

With 20% heavy hitters, the paper reports up to 29x throughput over offloading-based baselines on OPT models. It also gives a submodularity argument for why greedy eviction is reasonable.

H2O has two systems problems that matter more than its benchmark numbers:

- **It needs attention scores.** Fused FlashAttention kernels never write the n-wide score matrix to memory; that is the point of their design ([Week 17](../../w17/)). Getting scores back means a slower kernel or an extra pass.
- **Accumulated scores look backwards.** They reward tokens that mattered for earlier steps, not necessarily for the next question.

The second problem is the seed of the next lesson: the tokens that matter depend on the question, and the question may not have arrived yet.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2309.17453v4">Efficient Streaming Language Models with Attention Sinks</a> (Xiao et al., ICLR 2024): StreamingLLM; the attention-sink observation and sink-plus-window caching.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2306.14048v2">H2O: Heavy-Hitter Oracle for Efficient Generative Inference of Large Language Models</a> (Zhang et al., NeurIPS 2023): accumulated-attention eviction with a submodularity argument.</li>
</ul>

Next: policies that let the question choose what to keep, and why that clashes with how servers reuse cached documents.
