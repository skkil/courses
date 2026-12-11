---
course: "ml-systems"
week: 21
kind: "lesson"
order: 5
title: "Learned drafts: from small models to EAGLE-3"
minutes: 9
summary: "How do separate draft models, self-speculation, Medusa heads, EAGLE 1 to 3 and multi-token prediction heads trade draft cost against acceptance?"
covers:
  - "List the costs of a separate draft model, including memory that shrinks the batch"
  - "Explain why Medusa's acceptance falls with offset and EAGLE's does not"
  - "Describe what EAGLE-2 and EAGLE-3 changed"
  - "Recognise when a model ships its own draft (MTP)"
chapters:
  - { t: "0:00", title: "The hook: 6.5x at batch 1, 1.38x at batch 64" }
  - { t: "0:50", title: "Separate draft models and self-speculation" }
  - { t: "2:40", title: "Medusa: extra heads, one forward" }
  - { t: "4:10", title: "EAGLE 1, 2 and 3: drafting in feature space" }
  - { t: "6:40", title: "Multi-token prediction heads shipped with the model" }
  - { t: "8:00", title: "Recap" }
recap:
  - "A separate draft model needs the same tokenizer, costs its own weights and KV cache, and typically has a relative cost c of 0.1 to 0.3."
  - "Medusa heads predict several offsets from one hidden state at almost zero cost, but accuracy falls quickly with offset because each head cannot see the earlier guesses."
  - "EAGLE drafts autoregressively in feature space with one small layer and the target's LM head, which gives both a small c and a high α."
  - "EAGLE-2 grows the draft tree where draft confidence is high; EAGLE-3 fuses features from several layers and trains with training-time test."
  - "When a model ships multi-token prediction layers, the engine can use them as a draft with no per-target draft training."
---

[Lesson 4](../l04-the-speedup-model/) showed that speedup depends on two properties of the draft: how often it is right (α) and how much it costs (c). Every draft design in this lesson is an answer to one question: how do we raise α and lower c at the same time? We start with the original recipe and end with the method that is now the default in the main engines.

## Separate draft models

The original recipe is a smaller model of the same family, with the same tokenizer. The tokenizer must match, otherwise the draft's tokens cannot be verified position by position.

Its strength is that it needs no training and works for any target with a small sibling. Its costs are:

- **Memory.** The draft's own weights and its own KV cache sit in GPU memory. That memory is taken from the target's KV budget, which shrinks the batch the target can run.
- **Time.** A relative cost c of 0.1 to 0.3. From Lesson 4, that caps the speedup well below what a cheap head reaches.
- **Mismatch.** The draft's distribution differs from the target's, which limits α. Distilling the draft toward the target raises α, but requires a training pipeline per target.

## Self-speculation with early exit

LayerSkip (Elhoushi et al., ACL 2024) trains the target with layer dropout and an early-exit loss. Its first few layers can then act as the draft, and the remaining layers verify. There is one set of weights and one KV cache: the early layers' KV is reused by the verifier.

The catch is that the target must be trained or fine-tuned with this recipe. You cannot apply it to an arbitrary checkpoint.

## Medusa: extra heads, one forward

Medusa (Cai et al., ICML 2024) attaches K small heads to the target's last hidden state. Head k predicts the token at offset k + 1. A single target forward pass therefore produces the next token and K guesses for later positions, so the draft cost is nearly zero.

The weakness is structural. Head k predicts position t + k + 1 without seeing what was guessed at positions t + 1 to t + k. Its accuracy falls quickly with k. Medusa compensates by taking the top few candidates from each head and verifying a tree of combinations at once (Lesson 7).

The authors report more than 2.2x speedup for Medusa-1, where only the heads are trained and the backbone is frozen. Medusa-2 fine-tunes the backbone jointly and adds the typical-acceptance rule, which is not exactly distribution-preserving ([Lesson 3](../l03-lossless-in-practice/)).

## EAGLE 1, 2 and 3: autoregress in feature space

EAGLE (Li et al., ICML 2024) made two observations:

1. Predicting the target's next hidden feature (the top-layer vector before the LM head) is easier than predicting the next token.
2. Much of the draft's uncertainty comes from not knowing which token was actually sampled at the previous position.

So EAGLE's draft is a single transformer layer. It takes the target's top-layer feature plus the embedding of the sampled token, and autoregressively predicts the next feature. The target's own LM head turns that feature into a token distribution.

The draft runs several steps per round, but each step is one small layer, so c is very small. And because each guess conditions on the previous guess, α stays much higher than Medusa's at later positions.

<div class="keyidea">EAGLE gets both levers at once: a one-layer draft keeps c small, and drafting autoregressively from the target's own features keeps α high at every offset.</div>

**EAGLE-2** (EMNLP 2024) made the draft tree dynamic. The draft's own confidence turns out to approximate the acceptance probability well. So the tree is expanded where confidence is high and pruned elsewhere, instead of using a fixed shape.

**EAGLE-3** (NeurIPS 2025) changed two things. It fuses features from several target layers instead of only the top one. And it predicts tokens directly using "training-time test", which simulates multi-step drafting during training so that the draft learns to consume its own outputs.

The authors report speedups up to 6.5x, about 1.4x faster than EAGLE-2, and a 1.38x throughput improvement in SGLang at batch size 64. Put the last two numbers side by side. Up to 6.5x in the latency-bound setting and 1.38x at batch 64 is the central fact of this week in two numbers; Lesson 9 explains it.

EAGLE-3 is now the default model-based method in the main engines. vLLM's speculative decoding documentation lists <code>eagle3</code> as the method value for EAGLE-style drafting. llama.cpp has a <code>draft-eagle3</code> speculation type that loads an EAGLE-3 draft converted to GGUF. The EAGLE repository README tracks which engines support which version.

## Multi-token prediction heads trained with the model

Gloeckle et al. (ICML 2024) trained models with n output heads that predict the next n tokens from a shared trunk. This improved sample efficiency on code and made the extra heads usable as drafts for faster inference.

DeepSeek-V3 (2024) trained a sequential multi-token prediction (MTP) module as an auxiliary objective, and describes using it for speculative decoding at serving time. Since then, several open-weight families ship MTP layers, and engines expose them directly: vLLM's <code>"method": "mtp"</code> and llama.cpp's <code>draft-mtp</code>.

The serving lesson: when the model ships its own draft, the "training a draft per target" objection disappears.

| Draft | c | α at later offsets | Training needed |
|---|---|---|---|
| Separate draft model | 0.1 to 0.3 | moderate | none (or distillation) |
| LayerSkip early exit | fraction of target | moderate | retrain the target |
| Medusa heads | about 0 | falls fast | heads only |
| EAGLE-3 | small | high | one draft layer per target |
| MTP heads | small | high | done by the model vendor |

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2401.10774">Medusa: Simple LLM Inference Acceleration Framework with Multiple Decoding Heads</a> (Cai et al., ICML 2024): extra decoding heads plus tree verification; compare Medusa-1 (frozen backbone) and Medusa-2 (joint training, typical acceptance).</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2401.15077">EAGLE: Speculative Sampling Requires Rethinking Feature Uncertainty</a> (Li et al., ICML 2024): drafting in feature space; read the analysis of why feature-level drafting has higher acceptance.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2503.01840">EAGLE-3: Scaling up Inference Acceleration of Large Language Models via Training-Time Test</a> (Li et al., NeurIPS 2025): multi-layer feature fusion and training-time test; note both the best-case speedup and the batch-64 result.</li>
<li><span class="tag">Code</span><a href="https://raw.githubusercontent.com/SafeAILab/EAGLE/HEAD/README.md">EAGLE repository README</a> (SafeAILab): release history of EAGLE 1 to 3 and the list of engines that integrate them.</li>
</ul>

All of these drafts are models. The next lesson looks at drafts that are not models at all, and then compares every family in one table.
