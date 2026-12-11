---
course: "ml-systems"
week: 21
kind: "exercise"
order: 4
title: "Compare a chain with two token trees at batch 1 and 32"
minutes: 10
summary: "Which draft shape (a chain of 4, a full binary tree of depth 3, or a tree that branches only at the first position) commits the most tokens, and which should you deploy at batch 1 and at batch 32 on the Cloud tier?"
covers:
  - "Compute the expected accepted length of chains and trees"
  - "Choose a tree shape from its gain and its verification tokens under load"
chapters:
  - { t: "0:00", title: "The question: three draft shapes" }
  - { t: "1:00", title: "Expected accepted tokens, depth by depth" }
  - { t: "4:30", title: "Verify tokens at batch 1 and batch 32" }
  - { t: "7:00", title: "Which shape to deploy, and a check" }
---

## The problem

This exercise practises the tree analysis of [Lesson 7](../l07-token-trees/) and the knee of [Lesson 9](../l09-speculation-under-batching/).

A draft head has, at every position independently:

| Property | Value |
|---|---|
| Top-1 acceptance (its best guess is the target's greedy token) | 0.7 |
| Top-2 coverage (the target's greedy token is among its two best) | 0.85 |

Compare the expected accepted draft tokens per round of three shapes:

(a) a chain of depth 4 (4 nodes);
(b) a full binary tree of depth 3 (2 + 4 + 8 = 14 nodes);
(c) a tree that takes the top 2 only at the first position and chains after (2 + 2 × 3 = 8 nodes, depth 4).

Then decide which shape you would deploy at batch 1 and at batch 32 on the Cloud tier with an 8B BF16 target (compute knee about 295 tokens per step).

## Hints

<details class="qz"><summary>Hint 1</summary><p>Under greedy acceptance, the expected accepted length is the sum over depths of the probability that the path is correct down to that depth.</p></details>

<details class="qz"><summary>Hint 2</summary><p>In a full binary tree, depth d is reached correctly if the target's token was among the two children at every depth up to d: 0.85<sup>d</sup>. In shape (c), depth 1 uses top-2 coverage and every later depth uses top-1 acceptance.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Each request's verify step carries its nodes plus one root position (the last committed token). Multiply by 32 and compare with the knee.</p></details>

## Worked solution

1. *Chain (a).* Depth d is correct with probability 0.7<sup>d</sup>: 0.7 + 0.49 + 0.343 + 0.240 ≈ **1.77 accepted draft tokens**.

2. *Full binary tree (b).* Each depth is covered with probability 0.85 given the previous one was: 0.85 + 0.7225 + 0.614 ≈ **2.19**.

3. *Branch once, then chain (c).* Depth 1 uses top-2 coverage (0.85), then each further depth multiplies by 0.7: 0.85 + 0.595 + 0.417 + 0.292 ≈ **2.15**.

4. *Committed tokens per round.* Adding the bonus or correction token: about **2.77, 3.19 and 3.15** tokens per round for (a), (b) and (c).

5. *Batch 1.* One request verifies 5, 15 or 9 tokens (nodes plus the root position), all far below the 295-token knee. Every shape costs about one memory-bound step, so the one that commits the most wins: (b), with (c) almost as good using 8 nodes instead of 14.

6. *Batch 32.* The verify step carries 32 × 5 = 160, 32 × 15 = 480 and 32 × 9 = 288 tokens. Only (a) and (c) stay under the roughly 295-token knee, (c) only just. Shape (b) is about 480 / 295 ≈ 1.6 times past it, so its verify step takes about 1.6 times as long, for a gain of only 3.19 / 2.77 ≈ 1.15 times the chain's tokens: a net loss.

**Deploy (c) at low load, and shrink to the chain (a) as load grows; at batch 32 (c) sits right at the knee, so any further load should switch to the chain.**

**Sanity check.** The orderings make sense. A tree can never accept fewer tokens than the chain it contains, so (b) and (c) must beat (a), and they do. Branching pays most where the draft is least sure, which is at the first position here, so (c) captures most of (b)'s gain (2.15 against 2.19) with fewer than two thirds of its nodes. And the batch-32 conclusion matches Lesson 7's worked example: width that is free at batch 1 becomes the main cost under load.

## Takeaway

A tree's value is the probability mass of the paths it adds; its cost is its node count. Put branches where the draft is uncertain, and make the tree narrower as concurrency pushes the verify step toward the compute knee.
