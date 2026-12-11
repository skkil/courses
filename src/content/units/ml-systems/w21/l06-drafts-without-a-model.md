---
course: "ml-systems"
week: 21
kind: "lesson"
order: 6
title: "Drafts without a model, and comparing the families"
minutes: 8
summary: "How can lookups in the prompt, suffix trees over past outputs or the target's own Jacobi iterations serve as drafts, and how do all draft families compare?"
covers:
  - "Implement prompt-lookup drafting in a dozen lines"
  - "Explain when lookup drafts shine and when they are useless"
  - "Describe SuffixDecoding and lookahead decoding"
  - "Choose a draft family from cost, acceptance, memory and workload"
chapters:
  - { t: "0:00", title: "The hook: a draft that costs microseconds" }
  - { t: "0:50", title: "Prompt lookup, with code" }
  - { t: "3:00", title: "Suffix trees over the whole service" }
  - { t: "4:20", title: "Lookahead decoding: no draft at all" }
  - { t: "5:30", title: "All draft families in one table" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Prompt-lookup decoding proposes whatever followed the latest earlier occurrence of the last few tokens, at a cost of microseconds on the CPU (c close to 0)."
  - "Lookup drafts have very high acceptance when output copies input (RAG answers with quotes, code edits, extraction) and almost none on free-form chat."
  - "SuffixDecoding indexes the prompt and previous outputs of the whole service in suffix trees and adapts the draft length to match confidence, which suits agentic workloads."
  - "Lookahead decoding uses Jacobi iteration on the target itself and verifies harvested n-grams, trading extra FLOPs for fewer steps, so it pays only where FLOPs are free."
  - "No family wins everywhere: the right draft depends on the workload's copying behaviour, the memory budget, whether training is possible and the load."
---

[Lesson 5](../l05-learned-drafts/) pushed draft cost down to one small layer per step. This lesson goes all the way to zero. The cheapest possible draft is not a model at all but a lookup in text the system has already seen. We build one in a dozen lines, look at two more sophisticated model-free methods, and finish with a comparison of every draft family of the week.

## Prompt lookup: copy what followed last time

Prompt-lookup decoding works like this:

1. Take the last few generated tokens (say the last 3) as a key.
2. Find the most recent earlier occurrence of that key in the prompt or in the generated text.
3. Propose the tokens that followed it as the draft.
4. If there is no match, propose nothing this round and decode normally.

Here is the whole drafter, working on a list of tokens:

```python
def prompt_lookup(tokens, n_match=3, n_draft=5):
    """Propose up to n_draft tokens by finding the latest earlier occurrence
    of the last n_match tokens and copying what followed it."""
    key = tokens[-n_match:]
    for start in range(len(tokens) - n_match - 1, -1, -1):   # newest match first
        if tokens[start:start + n_match] == key:
            return tokens[start + n_match:start + n_match + n_draft]
    return []                                                # no match: no draft this round

context = "def area ( r ) : return 3.14 * r * r </s> rename area to disk_area : def disk_area ( r ) :".split()
print(prompt_lookup(context))
```

It prints `['return', '3.14', '*', 'r', '*']`. The model is in the middle of rewriting a function, and the drafter correctly guesses that the body is copied unchanged. The target verifies all five tokens in one pass.

Drafting costs microseconds on the CPU, so c ≈ 0. Acceptance is high exactly when the output copies the input: retrieval-augmented answers, summarisation with quotes, code editing, structured extraction. It is useless on free-form chat with short prompts, where there is nothing to copy.

Project B's document question-answering app ([Week 7](../../w07/)) is the textbook case where it shines: answers quote the retrieved passages.

<div class="keyidea">A lookup draft is nearly free, so its speedup is limited only by acceptance, which is either very high (the output copies text the system has seen) or near zero (it does not). Model-free drafts are a workload decision.</div>

## SuffixDecoding: lookups across the whole service

SuffixDecoding (Oliaro et al., NeurIPS 2025) generalises the lookup in two ways:

- It builds suffix trees over the prompt and over previous outputs of the whole service, not only the current request.
- It adapts how many tokens it speculates based on how confident the match is: a long, frequently seen match earns a long draft.

It targets agentic workloads, where the same tool calls, JSON fragments and plans recur across requests. vLLM exposes it as <code>"method": "suffix"</code>.

llama.cpp offers several lookup variants (<code>ngram-simple</code>, <code>ngram-map-k</code>, <code>ngram-mod</code>, <code>ngram-cache</code>) that differ in how matches are indexed. They can be combined in one comma-separated <code>--spec-type</code>.

## Lookahead decoding: drafting from the target's own Jacobi iterations

Lookahead decoding (Fu et al., ICML 2024) needs no draft at all. It treats decoding as solving a nonlinear system with Jacobi iteration:

1. Guess a window of future tokens.
2. Run the target on all of them in parallel and update the guesses.
3. Harvest n-grams that appear along the way into a pool.
4. Verify candidate n-grams from the pool in the same forward pass.

It trades extra FLOPs per step for fewer steps. So it is attractive exactly where FLOPs are free (batch 1 on a big GPU) and unattractive under load, where those FLOPs are needed for other requests.

## Comparing the families

<table class="tbl">
<thead><tr><th>Method</th><th>Draft cost c</th><th>Typical α behaviour</th><th>Extra memory</th><th>Needs training</th><th>Best workload</th></tr></thead>
<tbody>
<tr><td>Separate draft model</td><td>0.1 to 0.3</td><td>moderate, model-dependent</td><td>draft weights + draft KV</td><td>no (yes if distilled)</td><td>any, low load</td></tr>
<tr><td>LayerSkip self-speculation</td><td>fraction of target</td><td>moderate</td><td>none</td><td>target retraining</td><td>models trained for it</td></tr>
<tr><td>Medusa heads</td><td>≈ 0</td><td>falls fast with offset</td><td>small heads</td><td>heads</td><td>low load, short trees</td></tr>
<tr><td>EAGLE-3</td><td>small (one layer per step)</td><td>high</td><td>one layer + its KV</td><td>draft layer per target</td><td>general chat and reasoning</td></tr>
<tr><td>MTP heads</td><td>small</td><td>high</td><td>shipped with model</td><td>done by model vendor</td><td>models that ship MTP</td></tr>
<tr><td>Prompt lookup, n-gram</td><td>≈ 0 (CPU)</td><td>very high or zero</td><td>none</td><td>no</td><td>RAG, edits, extraction</td></tr>
<tr><td>Suffix decoding</td><td>≈ 0 (CPU)</td><td>high on repetitive services</td><td>suffix trees in host RAM</td><td>no</td><td>agents, repeated formats</td></tr>
<tr><td>Lookahead</td><td>extra target FLOPs</td><td>moderate</td><td>n-gram pool</td><td>no</td><td>batch 1 on large GPUs</td></tr>
</tbody></table>

Read the table with Lesson 4's formula in mind. With c ≈ 0, S is simply the expected tokens per round, (1 − α<sup>γ+1</sup>)/(1 − α). A lookup draft at α = 0.9 with γ = 8 would commit about 6.1 tokens per round; at α = 0.1 it commits about 1.1, and costs nothing either way. That is why engines can leave n-gram lookup on for copy-heavy services even when model drafts do not pay.

A practical pattern follows: combine a model draft for general text with a lookup draft for copy-heavy requests, and let the workload decide. The lab measures both on two prompt sets, one free-form and one copy-heavy.

## Go deeper

<ul class="reads">
<li><span class="tag">Code</span><a href="https://www.github.com/apoorvumang/prompt-lookup-decoding">Prompt lookup decoding</a> (Saxena, 2023): the original short n-gram drafter; read it in ten minutes before reading the engine versions.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2411.04975v2">SuffixDecoding: Extreme Speculative Decoding for Emerging AI Applications</a> (Oliaro et al., NeurIPS 2025): model-free speculation from suffix trees over prompts and past outputs, aimed at agentic workloads.</li>
<li><span class="tag">Blog</span><a href="https://lmsys.org/blog/2023-11-21-lookahead-decoding/">Break the Sequential Dependency of LLM Inference Using Lookahead Decoding</a> (LMSYS, 2023): the accessible version of the lookahead paper, with animations of Jacobi decoding.</li>
</ul>

So far every draft has been a single chain of guesses. The next lesson branches the chain into a tree and asks what that costs.
