---
course: "ml-systems"
week: 20
kind: "exercise"
order: 2
title: "What a prefix cache is worth to a chat service"
minutes: 10
summary: "Count the prefill tokens of a six-turn conversation with no cache, a perfect cache and a cache that keeps history only 60 percent of the time, and convert the difference into GPU-seconds."
covers:
  - "Summing prefill work over a multi-turn conversation"
  - "Expected savings under a partial cache"
  - "Converting tokens into GPU-seconds"
chapters:
  - { t: "0:00", title: "The question: six turns, three caches" }
  - { t: "1:00", title: "The prompt at turn t" }
  - { t: "3:00", title: "No cache, perfect cache, partial cache" }
  - { t: "6:30", title: "GPU-seconds per 1,000 conversations" }
  - { t: "8:30", title: "Sanity check" }
---

## The problem

This exercise practises [Lesson 20.4](../l04-prefix-caching-basics/).

A chat service runs an 8B BF16 model on H100s with a prefill rate R_prefill = 30,000 tokens per second per GPU (an estimate). Every prompt starts with a 1,500-token system prompt. A conversation has 6 turns; each turn adds 80 user tokens and 300 assistant tokens.

| Given | Value |
|---|---|
| System prompt | 1,500 tokens |
| Turns per conversation | 6 |
| New user tokens per turn | 80 |
| Assistant tokens per turn | 300 |
| R_prefill | 30,000 tokens/s per GPU (estimate) |
| Partial cache | keeps the system prompt always; keeps a conversation's history between turns with probability 0.6 |

Compute the prefill tokens per conversation:

- (a) with no caching,
- (b) with a perfect cache,
- (c) with the partial cache described in the table.

Then convert each into GPU-seconds of prefill per 1,000 conversations.

## Hints

<details class="qz"><summary>Hint 1</summary><p>Write the prompt length at turn t (t = 1 to 6) as the system prompt, plus everything earlier turns added, plus the new question. Each earlier turn added 80 + 300 = 380 tokens.</p></details>
<details class="qz"><summary>Hint 2</summary><p>With a perfect cache, what is the only part of each prompt that was never computed before? Remember that the assistant's earlier answers already have KV: it was produced while they were generated.</p></details>
<details class="qz"><summary>Hint 3</summary><p>For the partial cache, at each turn the history is recomputed with probability 0.4. The expected recomputation is 0.4 times the total history length summed over turns; the new tokens are always computed.</p></details>

## Worked solution

1. **Prompt length at turn t.** The prompt is the system prompt, the 380 tokens added by each of the t − 1 earlier turns, and the 80 new user tokens: 1,500 + 380(t − 1) + 80. For t = 1 to 6 that is 1,580, 1,960, 2,340, 2,720, 3,100 and 3,480 tokens.
2. **(a) No cache.** Every prompt is prefilled in full. Sum: 6 × 1,580 + 380 × (0 + 1 + 2 + 3 + 4 + 5) = 9,480 + 5,700 = **15,180 prefill tokens** per conversation.
3. **(b) Perfect cache.** The system prompt is computed once and shared by every conversation, so per conversation its cost amortises to nearly zero. Each turn's history (earlier questions and answers) is cached, because its KV was produced during earlier prefills and decodes. Only the 80 new tokens per turn are computed: 6 × 80 = **480 prefill tokens**.
4. **(c) Partial cache.** The system prompt is always kept. The history at turn t is 380(t − 1) tokens, summing to 5,700 over the six turns; it is recomputed with probability 0.4. Expected recomputation: 0.4 × 5,700 = 2,280 tokens. Add the 480 new tokens: **2,760 prefill tokens**.
5. **GPU-seconds per 1,000 conversations.** Multiply by 1,000 and divide by 30,000 tokens per second.
   - No cache: 15,180,000 / 30,000 ≈ **506 GPU-seconds**.
   - Partial cache: 2,760,000 / 30,000 = **92 GPU-seconds**.
   - Perfect cache: 480,000 / 30,000 = **16 GPU-seconds**.

Even the imperfect cache removes 1 − 2,760 / 15,180 ≈ 82 percent of prefill work, which is why keeping history, in GPU memory or a lower tier, is worth paying for.

**Sanity check.** Two limits bracket the answer. If the history were never kept (but the system prompt still were), (c) would become 5,700 + 480 = 6,180, still far below 15,180, because the system prompt alone is 9,000 of the no-cache tokens (6 × 1,500). With a 100 percent history hit rate, (c) becomes 480, equal to (b). The answer 2,760 lies between them, as it must. A small detail does not change the result: the very last token of each answer was sampled but never fed back, so its KV does not exist and costs one extra prefill token per turn.

## Takeaway

In multi-turn chat the work that caching saves grows quadratically with the number of turns, while the new work grows linearly, so the value of a cache rises with conversation length; even a cache that misses 40 percent of the time removes most of the prefill.
