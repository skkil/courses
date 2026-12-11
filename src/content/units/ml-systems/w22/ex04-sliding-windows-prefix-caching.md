---
course: "ml-systems"
week: 22
kind: "exercise"
order: 4
title: "Sliding windows meet a cached 30K-token prefix"
minutes: 10
summary: "Compute the prefix KV of a 5:1 local/global model with full-size and window-size local caches, and design two ways to keep prefix reuse working."
covers:
  - "KV bytes for a local/global hybrid with and without window-size caches"
  - "Which prefix reuses survive a window-size cache"
  - "Two engine designs that recover reuse"
chapters:
  - { t: "0:00", title: "The question: a RAG prefix on a hybrid model" }
  - { t: "1:20", title: "KV per layer and token, and the layer split" }
  - { t: "3:20", title: "Full-size versus window-size caches" }
  - { t: "5:30", title: "What reuse survives, and two designs" }
  - { t: "8:30", title: "Sanity check" }
---

## The problem

This exercise practises [Lesson 22.4](../l04-gqa-mla-and-windows/) and [Lesson 22.5](../l05-serving-hybrid-models/).

A model has 48 layers in a 5:1 local/global pattern, with a 1,024-token window in the local layers. Each layer has 8 KV heads of dimension 128, stored in BF16. A RAG application sends a 30K-token (30,000) shared prefix (system prompt plus documents) followed by user questions.

- (a) Compute the KV bytes per request for the prefix with full-size caches and with window-size caches for the local layers.
- (b) Explain what happens to prefix-cache reuse with the window-size cache, and propose two engine designs that recover reuse.

## Hints

<details class="qz"><summary>Hint 1</summary><p>KV per layer per token is 2 (K and V) × KV heads × head dimension × 2 bytes. A 5:1 pattern over 48 layers gives 8 global and 40 local layers.</p></details>

<details class="qz"><summary>Hint 2</summary><p>With window-size caches, global layers still hold all 30,000 tokens; local layers hold only 1,024.</p></details>

<details class="qz"><summary>Hint 3</summary><p>For (b), ask which positions' local KV exists after the prefix has been processed, and what a request needs if it continues from the end versus branches from an earlier point.</p></details>

## Worked solution

1. **Per layer per token.** 2 × 8 × 128 × 2 = **4,096 B**.
2. **Layer split.** 48 layers in groups of six (five local, one global): **8 global, 40 local**.
3. **(a) Full-size caches.** 48 × 30,000 × 4,096 B ≈ **5.9 GB**.
4. **(a) Window-size caches.** Global: 8 × 30,000 × 4,096 B ≈ 0.98 GB. Local: 40 × 1,024 × 4,096 B ≈ 0.17 GB. Total ≈ **1.15 GB**, about **5x smaller**.
5. **(b) What survives.** After the prefix, each local layer holds only the KV of the last 1,024 prefix tokens. A new request with the same 30K prefix can reuse the global layers' KV. It can reuse the local layers' KV only if it continues from exactly the end of the prefix, because then the window content is the same. It cannot branch from an earlier point (for example a shorter shared prefix, such as the system prompt with different documents), because the local entries for that point are gone and must be recomputed.
6. **(b) Design 1: full-size local caches for shared prefixes.** Keep full-size local caches for blocks marked as shared prefixes. This spends memory to keep reuse; it is what llama.cpp's full-size sliding-window option (<code>--swa-full</code>) does for all requests.
7. **(b) Design 2: window checkpoints.** Checkpoint the local layers' window state at chosen block boundaries (every 4K tokens, say). Any request matching up to a checkpoint restores that window and recomputes at most one segment. With a checkpoint every 4K tokens, each checkpoint costs 40 × 1,024 × 4,096 B ≈ 0.17 GB, so the seven checkpoints of a 30K prefix cost about 1.2 GB, still well below the extra 4.7 GB that full-size local caches would need.

Sanity check: the window-size saving approaches the ratio of all layers to global layers, 48/8 = 6, as the prefix grows; at 30K tokens the local layers still hold 1,024/30,000 of their full size, so the ratio is 5.9 / 1.15 ≈ 5.1, just under 6, as expected.

## Takeaway

Windowed layers save memory by forgetting, and prefix caching needs to remember. Every hybrid-model deployment must decide how much of the saving to spend on reuse, by full-size caches for shared prefixes or by checkpoints.
