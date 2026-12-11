---
course: "ml-systems"
week: 22
kind: "lesson"
order: 8
title: "Fewer bits, fewer reads: KV quantisation and sparse attention"
minutes: 10
summary: "How do KV quantisation, query-aware page selection and sparse prefill cut long-context cost without deleting tokens, and how do all compression families compare?"
covers:
  - "Why keys and values are quantised differently (KIVI, KVQuant, FP8)"
  - "How Quest bounds each page's attention score and reads only the top pages"
  - "Sparse prefill (MInference) versus trained sparsity (NSA)"
  - "Comparing six compression families on memory, bandwidth, prefill and reuse safety"
chapters:
  - { t: "0:00", title: "Keep every token: two ways" }
  - { t: "0:40", title: "KV quantisation: keys have outlier channels" }
  - { t: "3:00", title: "Quest: bound each page, read the top ones" }
  - { t: "5:20", title: "Sparse prefill and trained sparsity" }
  - { t: "7:20", title: "The comparison table" }
  - { t: "9:10", title: "Recap" }
recap:
  - "Keys have outlier channels and values do not, so KIVI quantises keys per channel and values per token, down to 2 bits, with recent tokens kept in full precision."
  - "KV quantisation is query-independent and composes with everything, which makes it the safest compression to deploy, but it saves only a constant factor (2x for FP8, about 4x to 8x at 4 and 2 bits)."
  - "Quest keeps every page but reads only the pages whose min/max key bounds allow a high score for the current query, so it saves bandwidth, not memory, and is safe for later questions."
  - "MInference makes prefill attention sparse with per-head patterns detected online and keeps the full KV; Native Sparse Attention trains the sparsity into the model."
---

[Lesson 22.7](../l07-query-aware-eviction/) showed that deleting tokens is risky when the next question is unknown. This lesson covers the families that keep every token. One stores each entry in fewer bits. The other keeps everything but reads only what the current step needs, at decode or at prefill.

We finish with one table that compares all the compression families of this week.

## KV quantisation: same tokens, fewer bits

Quantisation keeps every token but shrinks each entry, for example from 16-bit to 8-bit or 4-bit numbers with a shared scale per group. For Qwen3-8B at 128K tokens (131,072), the KV cache shrinks as follows (ignoring the small cost of scales):

| KV format | Bits per element | KV at 128K | Factor |
|---|---|---|---|
| BF16 | 16 | 19.3 GB | 1x |
| FP8 | 8 | 9.7 GB | 2x |
| 4-bit | 4 | 4.8 GB | 4x |
| 2-bit | 2 | 2.4 GB | 8x |

Keys and values behave differently, and good methods treat them differently. Keys have **outlier channels**: a few of the d<sub>h</sub> dimensions have large magnitude across almost all tokens. If you quantise a key vector per token, one shared scale must cover the outlier, and every small dimension loses its precision. Values have no such channels.

KIVI (Liu et al., ICML 2024) therefore quantises:

1. **keys per channel**: one scale per dimension across a group of tokens, so the outlier channel gets its own scale;
2. **values per token**: one scale per token vector, which suits their more uniform channels;
3. down to **2 bits**, while keeping a small window of recent tokens in full precision until a full group has accumulated.

KVQuant (Hooper et al., NeurIPS 2024) adds pre-RoPE key quantisation (quantise keys before the rotary embedding mixes the outlier channels into their neighbours) and non-uniform quantisation levels.

In engines, FP8 KV is the production default on Hopper-class GPUs (vLLM's <code>--kv-cache-dtype fp8</code>). llama.cpp offers <code>q8_0</code>, <code>q4_0</code> and other cache types through <code>-ctk</code> and <code>-ctv</code>; a quantised V cache needs the flash-attention path (<code>-fa on</code>).

Quantisation composes with everything else and does not depend on the question, which makes it the safest compression to deploy. Its limit is that it saves a constant factor (2x for FP8, about 4x to 8x at 4 and 2 bits), while eviction can save orders of magnitude.

## Query-aware sparse attention at decode time

Instead of deleting entries, keep them all but read only the ones that matter for the current query. Quest (Tang et al., ICML 2024) works on KV pages, the fixed-size blocks of a paged cache ([Week 20](../../w20/)).

1. **When a page fills**, store two small vectors with it: the element-wise minimum and maximum of its keys.
2. **At each decode step**, bound each page's highest possible score. For each dimension j, the largest value of q<sub>j</sub>·k<sub>j</sub> over the page is max(q<sub>j</sub>·min<sub>j</sub>, q<sub>j</sub>·max<sub>j</sub>); summing over j gives an upper bound on q·k for any key in the page.
3. **Load only the top-K pages** by this bound and compute exact attention over them.

Because nothing is deleted, a later question can still reach any page: Quest is robust to the multi-turn problem by construction. It saves bandwidth and time but not memory. For Qwen3-8B at 128K, reading 1/8 of the pages turns a decode step of (16 + 19.3) GB / 3.35 TB/s = 10.5 ms into (16 + 2.4) GB / 3.35 TB/s = 5.5 ms, while all 19.3 GB still sit in memory.

That is the right trade on large GPUs and the wrong one on the Entry tier, where memory is the wall ([Lesson 22.3](../l03-entry-tier-and-flash-decoding/)). Combinations exist that keep the full cache on the CPU and bring selected pages to the GPU (offloading-based sparse attention), turning KV capacity into a PCIe bandwidth problem ([Week 14](../../w14/)).

<div class="keyidea">Storage format and read selection are complementary: quantisation shrinks what is stored, page selection shrinks what is read per step, and neither deletes information a later question might need.</div>

## Sparse prefill and trained sparsity

The quadratic term lives in prefill, and two lines of work attack it.

**MInference** (Jiang et al., NeurIPS 2024) observes that long-context prefill attention follows a few recognisable patterns per head: vertical lines (a few columns that every query attends to), slashes (fixed relative offsets) and blocks. It estimates each head's pattern online with a cheap probe, then runs sparse kernels that compute only those regions. It targets the quadratic prefill term and keeps the full KV, which is why SCBench found this kind of method robust in multi-turn use.

**Native Sparse Attention** (NSA; DeepSeek, ACL 2025) goes further and trains the model with a hierarchical sparse attention. Each query combines three views: compressed coarse tokens (summaries of blocks), selected fine-grained blocks, and a local window. The design is hardware-aligned, meaning blocks are sized for efficient GPU loads. The paper reports speedups over full attention for decoding, forward and backward passes at 64K length.

Trained sparsity is the long-term direction, because the model learns what it can skip. Post-hoc sparsity is what you can deploy on existing checkpoints today.

## Comparing the compression families

<table class="tbl">
<thead><tr><th>Family</th><th>Saves memory</th><th>Saves decode bandwidth</th><th>Saves prefill</th><th>Safe for multi-turn reuse</th><th>Needs attention scores</th></tr></thead>
<tbody>
<tr><td>Sink + window (StreamingLLM)</td><td>yes, bounded</td><td>yes</td><td>no</td><td>no (forgets)</td><td>no</td></tr>
<tr><td>H2O, SnapKV, PyramidKV</td><td>yes, large</td><td>yes</td><td>no</td><td>poor</td><td>yes</td></tr>
<tr><td>DuoAttention</td><td>yes, moderate</td><td>yes</td><td>partly</td><td>good (static heads)</td><td>offline only</td></tr>
<tr><td>KV quantisation (FP8, KIVI)</td><td>2x to 8x</td><td>2x to 8x</td><td>no</td><td>yes</td><td>no</td></tr>
<tr><td>Quest-style page selection</td><td>no</td><td>yes</td><td>no</td><td>yes</td><td>no (page bounds)</td></tr>
<tr><td>MInference sparse prefill</td><td>no</td><td>no</td><td>yes</td><td>yes</td><td>probe only</td></tr>
</tbody></table>

Read the table by the column you care about. If memory is the wall, only the first four rows help, and only quantisation is both large-ish and safe. If decode bandwidth is the wall, page selection is safe and composes with quantisation. If TTFT is the wall, only sparse prefill (and prefix caching) touch it.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2402.02750">KIVI: A Tuning-Free Asymmetric 2bit Quantization for KV Cache</a> (Liu et al., ICML 2024): per-channel keys, per-token values, and why keys and values need different treatment.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2406.10774v1">Quest: Query-Aware Sparsity for Efficient Long-Context LLM Inference</a> (Tang et al., ICML 2024): per-page key bounds and top-K page reads at decode time, without deleting KV.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2407.02490v2">MInference 1.0: Accelerating Pre-filling for Long-Context LLMs via Dynamic Sparse Attention</a> (Jiang et al., NeurIPS 2024): per-head sparse patterns detected online to cut the quadratic prefill.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2502.11089v2">Native Sparse Attention: Hardware-Aligned and Natively Trainable Sparse Attention</a> (Yuan et al., ACL 2025): trained hierarchical sparsity combining compressed and selected tokens.</li>
</ul>

All of these work inside one device. When one device cannot hold the KV or finish the prefill fast enough, the last family splits the sequence across devices, starting with ring attention.
