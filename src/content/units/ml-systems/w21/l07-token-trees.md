---
course: "ml-systems"
week: 21
kind: "lesson"
order: 7
title: "Token trees and tree attention"
minutes: 8
summary: "Why verify a tree of candidate continuations instead of one chain, how does one forward pass check every branch, and when does a wide tree stop paying?"
covers:
  - "Build the tree attention mask and depth-based positions for a small tree"
  - "Compute the expected accepted length of a tree and grow the best tree greedily"
  - "Compare a wide tree with a chain at batch 1 and at batch 16 on the Cloud tier"
chapters:
  - { t: "0:00", title: "The hook: one wrong guess wastes the rest of the chain" }
  - { t: "1:00", title: "Tree attention: a mask and depth-based positions" }
  - { t: "3:10", title: "Choosing the tree: expected accepted length" }
  - { t: "4:40", title: "Worked example: a 64-node tree under load" }
  - { t: "7:00", title: "Recap" }
recap:
  - "A token tree lets the target verify several alternative continuations in one forward pass and keep the longest accepted path."
  - "Tree verification flattens N nodes into one sequence with a mask that lets each node see the committed prefix and its own ancestors only, and assigns RoPE positions by depth."
  - "Verification cost grows with the number of nodes N, not the depth: a 60-node tree of depth 6 costs as much as a chain of 60."
  - "Under greedy acceptance, a tree's expected accepted length is the sum over nodes of the probability that the path to the node is correct, so the best tree is grown by repeatedly adding the most probable leaf."
  - "Tree width must shrink with load: on the Cloud tier at 16 concurrent requests a chain beats a 64-node tree by about 2.8x per request."
---

[Lesson 6](../l06-drafts-without-a-model/) ended with every draft producing a single chain of γ guesses. A chain has a weakness: one wrong token at position 2 wastes positions 3 to γ, even if the draft's second choice at position 2 was right. This lesson branches the chain into a tree, shows how one forward pass verifies every branch, and then prices the tree under load.

## Why trees

Suppose the draft proposes its top two candidates at each of the first few positions. The target can verify all branches in one forward pass and keep the longest accepted path. Where the draft was unsure, a second guess often rescues the round.

SpecInfer (Miao et al., ASPLOS 2024) introduced token-tree verification for serving. It merges guesses from several small speculative models into a tree and verifies the whole tree with one target pass using a tree-structured attention mask. Medusa and EAGLE-2 ([Lesson 5](../l05-learned-drafts/)) build trees from a single draft's top candidates.

## Tree attention

Flatten the tree into a sequence of N nodes. Node i may attend to the committed prefix and to its own ancestors, but not to siblings or cousins. That is a sparse N × N mask on top of full attention to the KV cache.

Take a small tree: after the committed prefix, the draft proposes "the" or "a" at depth 1, then "cat" after "the" and "dog" after "a" at depth 2. Flattened order: the, a, cat, dog.

| Node (depth) | sees "the" | sees "a" | sees "cat" | sees "dog" | RoPE position |
|---|---|---|---|---|---|
| the (1) | yes | no | no | no | prefix + 1 |
| a (1) | no | yes | no | no | prefix + 1 |
| cat (2) | yes | no | yes | no | prefix + 2 |
| dog (2) | no | yes | no | yes | prefix + 2 |

Every node also sees the whole committed prefix. Positions (for RoPE, the rotary position encoding) are assigned by depth, not by flattened index: "cat" and "dog" are both the second token after the prefix.

Verification is still one forward pass over N tokens. The detail that matters for systems: N, not the depth, is what costs compute. A tree with 60 nodes and depth 6 costs as much to verify as a chain of 60.

## Choosing the tree

For greedy acceptance, the expected accepted length of a tree is the sum over nodes of the probability that the path to that node is entirely correct. Each node contributes one expected token if everything above it was right.

If you know, or can estimate, per-node acceptance probabilities, the best tree of N nodes is built greedily:

1. Start from the root (the committed prefix).
2. Among all possible children of the current tree, add the leaf whose path probability is highest.
3. Repeat until the tree has N nodes.

EAGLE-2's contribution is that draft confidence is a good enough estimate of these probabilities to do this online, per request. Under sampling (temperature above 0), multi-candidate acceptance needs a generalised rule: try the candidates in turn, each against the residual left by the previous rejection. SpecInfer and later work derive it.

<div class="keyidea">A tree buys acceptance with verification tokens: the expected gain grows with the probability mass of the paths you add, but the cost grows with every node. Worth it while verification is free, wasteful once it is not.</div>

## Worked example: the price of a wide tree under load

**Inputs.** Cloud tier (H100 SXM: 3.35 TB/s, about 990 dense BF16 TFLOPS). An 8B target in BF16: 16 GB of weights and 16 GFLOP per token. Suppose a tree of N = 64 nodes gives an expected 3.5 committed tokens per round, while a chain of γ = 4 gives 2.8. These are plausible orders of magnitude for a good head; the lab measures real ones. Draft cost is ignored here.

**Step 1: the memory-bound step and the knee.** A memory-bound step reads 16 GB at 3.35 TB/s: about 4.8 ms. The compute time for n tokens is n × 16 GFLOP / 990 TFLOPS, which equals 4.8 ms at about 295 tokens. That is the knee from [Lesson 1](../l01-idle-compute-in-decode/).

**Step 2: batch 1.** One request verifies 64 tokens per step, well below the 295-token knee. Both tree and chain take about 4.8 ms per round, so the tree wins: 3.5 tokens against 2.8.

**Step 3: 16 concurrent requests, tree.** The verify step carries 16 × 64 = 1,024 tokens, about 3.5 times past the knee. It is compute-bound: 1,024 × 16 GFLOP / 990 TFLOPS ≈ 16.5 ms. Each request gains 3.5 tokens per 16.5 ms, about 0.21 tokens/ms.

**Step 4: 16 concurrent requests, chain.** The verify step carries 16 × 5 = 80 tokens, still memory-bound at about 4.8 ms. Each request gains 2.8 tokens per 4.8 ms, about 0.58 tokens/ms.

**Result.** At 16 concurrent requests the chain wins by a factor of about 0.58 / 0.21 ≈ 2.8. Tree width must shrink with load. Engines that fix the tree shape at start-up leave this on the table. [Exercise 4](../ex04-tree-versus-chain/) repeats the comparison with three concrete tree shapes.

## Go deeper

<ul class="reads">
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2305.09781v4">SpecInfer: Accelerating Large Language Model Serving with Tree-based Speculative Inference and Verification</a> (Miao et al., ASPLOS 2024): token trees, tree attention masks and multi-candidate verification for serving.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2406.16858">EAGLE-2: Faster Inference of Language Models with Dynamic Draft Trees</a> (Li et al., EMNLP 2024): draft confidence as a proxy for acceptance, used to grow trees per request.</li>
</ul>

Trees, chains and drafts all have to live inside a real engine, with paged KV, a scheduler and CUDA graphs. The next lesson opens the engine and lists what speculation costs there that the simple model leaves out.
