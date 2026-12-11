---
course: "ml-systems"
week: 22
kind: "lesson"
order: 5
title: "Serving hybrid models: windows, reuse and recurrent state"
minutes: 8
summary: "What do sliding-window and linear-attention layers do to an engine's memory manager, prefix cache and speculative decoding?"
covers:
  - "Why windowed layers need their own cache type and break long prefix reuse"
  - "How linear attention and state-space layers trade a growing cache for a fixed state"
  - "Reading config.json to size a deployment"
chapters:
  - { t: "0:00", title: "Two cache shapes in one model" }
  - { t: "1:40", title: "Windows versus prefix caching" }
  - { t: "3:20", title: "Linear attention and state-space layers" }
  - { t: "5:10", title: "The lever table and what to read in config.json" }
  - { t: "7:00", title: "Recap" }
recap:
  - "A model with local and global layers has two cache shapes, so the engine must allocate KV per layer type."
  - "Once a window slides past a block, the local layers' KV for it is gone, so a later request cannot branch from inside that prefix unless the engine kept a full-size cache or a checkpoint."
  - "Linear-attention and state-space layers keep a fixed-size state per layer, constant in n, but cannot retrieve arbitrary distant details exactly; hybrids keep a few full-attention layers for that."
  - "Hybrid models need state checkpoints for prefix caching, state rollback for speculative decoding, and memory accounting that mixes fixed states with paged KV."
  - "Read config.json before sizing a deployment: KV heads, window size, per-layer attention types and latent dimensions decide the memory plan."
---

[Lesson 22.4](../l04-gqa-mla-and-windows/) showed that windowed layers can cut KV memory by about 6x at 128K tokens. That saving lands on the engine as a design problem. This lesson looks at the serving consequences of windows and of a more radical lever, layers with no growing cache at all, and ends with the table every deployment plan should start from.

## Two cache shapes in one model

In a local/global hybrid, a global layer's cache grows with the context while a local layer's cache stops at w entries. A memory manager that allocates "one KV slot per token, for all layers" wastes the whole saving.

Engines therefore allocate per layer type. vLLM's v1 KV cache manager groups layers by attention type for this reason, so that each group gets its own block allocation. llama.cpp keeps a separate, smaller cache for its sliding-window layers. Both are examples of a general rule: the engine's memory layout must follow the model's attention pattern.

## Windows versus prefix caching

The subtle cost is reuse. Prefix caching ([Week 20](../../w20/)) keeps the KV of a shared prefix (a system prompt, a document) so that later requests skip its prefill. It works block by block: a new request reuses every cached block that matches its own beginning.

Now consider a local layer with a 1,024-token window and a 30K-token cached prefix. As the prefix was processed, the window slid forward. When prefill ends, the local layer holds only the KV of the last 1,024 tokens. Two cases follow:

1. A new request that continues from **exactly the end** of the prefix can reuse everything: the global layers have all their KV and the local layers have the window they need.
2. A request that shares only the first 10K tokens and then **branches** needs the local layers' window at position 10K. That KV was dropped long ago, so the engine must recompute.

There are two ways to recover reuse. Keep a full-size cache for the local layers (llama.cpp's <code>--swa-full</code> option, "use full-size SWA cache"), which spends the memory the windows saved.

Or save checkpoints of the window state at chosen block boundaries, so a branching request restores the nearest checkpoint and recomputes at most one segment. llama-server already keeps a few such context checkpoints per slot (<code>--ctx-checkpoints</code>, also spelled <code>--swa-checkpoints</code>, in the server documentation we checked in December 2026). [Exercise 22.4](../ex04-sliding-windows-prefix-caching/) puts numbers on both.

## Linear attention and state-space layers

Linear-attention and state-space layers (Mamba and descendants such as gated DeltaNet) go further. They replace the growing KV cache with a fixed-size recurrent state: per layer, memory is constant in n, and decode cost per token is constant too. A state-space layer updates its state with each token, roughly like a learned running summary.

The price is expressiveness for exact retrieval. A fixed-size state cannot be guaranteed to remember an arbitrary 5-digit number from 500K tokens ago.

The 2025 consensus answer is again a hybrid: a few full-attention layers for retrieval, many linear layers for everything else. Kimi Linear, for example, mixes its linear "Kimi Delta Attention" layers with latent-attention layers. With a 48B-total, 3B-active model it reports up to 75% less KV cache and up to 6x decoding throughput at a 1M-token context, relative to full MLA.

<div class="keyidea">Every architectural KV saving moves complexity into the engine: per-layer cache types, lost or checkpointed prefix reuse, and recurrent state that must be saved and rolled back. The model card's "supports 1M tokens" says nothing about these costs.</div>

Serving hybrids raises three concrete systems issues:

- **Prefix caching** needs the recurrent state checkpointed at block boundaries; a state is a summary of everything before it, so there is nothing to reuse "from the middle" otherwise.
- **Speculative decoding** ([Week 21](../../w21/)) needs state rollback: if draft tokens are rejected, the state must return to the last accepted token, while paged KV can simply drop entries.
- **Memory accounting** must mix fixed-size states (per request, independent of length) with paged KV (growing with length).

## The lever table

<table class="tbl">
<thead><tr><th>Lever</th><th>KV growth</th><th>Prefill cost</th><th>Retrieval fidelity</th><th>Serving complication</th></tr></thead>
<tbody>
<tr><td>GQA</td><td>linear, /group</td><td>quadratic</td><td>full</td><td>TP limited by KV heads</td></tr>
<tr><td>MLA</td><td>linear, small constant</td><td>quadratic</td><td>full</td><td>special kernels; no head split</td></tr>
<tr><td>Sliding window everywhere</td><td>bounded</td><td>linear</td><td>indirect only</td><td>breaks long prefix reuse</td></tr>
<tr><td>Local/global hybrid</td><td>linear, small fraction</td><td>quadratic in global layers</td><td>full in global layers</td><td>two cache types</td></tr>
<tr><td>Linear attention or SSM hybrid</td><td>constant state + few full layers</td><td>near linear</td><td>depends on full layers</td><td>state checkpoints, rollback</td></tr>
</tbody></table>

The point for a server engineer: these choices are made by the model vendor, but they determine your memory planning, your prefix-cache hit rate and your kernels. Read <code>config.json</code> before sizing a deployment. Look for <code>num_key_value_heads</code>, <code>sliding_window</code>, <code>layer_types</code> or other per-layer attention patterns, and latent dimensions. Five minutes with that file can change a capacity plan by a factor of five.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2312.00752">Mamba: Linear-Time Sequence Modeling with Selective State Spaces</a> (Gu and Dao, 2023): selective state spaces, the fixed-size-state alternative to a KV cache.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2510.26692">Kimi Linear: An Expressive, Efficient Attention Architecture</a> (Kimi Team, 2025): a hybrid of linear and latent-attention layers with an open vLLM implementation; a current data point for hybrid serving.</li>
</ul>

Architecture is the vendor's choice. The next lesson turns to what you can do to any trained model without retraining: evict KV entries.
