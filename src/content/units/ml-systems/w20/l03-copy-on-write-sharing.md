---
course: "ml-systems"
week: 20
kind: "lesson"
order: 3
title: "Sharing KV blocks with copy-on-write"
minutes: 6
summary: "How do reference counts and copy-on-write let several sequences share one prompt's KV, and how much memory does that save for parallel sampling and beam search?"
covers:
  - "Reference counts on physical KV blocks"
  - "Copy-on-write when a branch writes into a shared, partly filled block"
  - "Sizing the memory saved for parallel sampling"
chapters:
  - { t: "0:00", title: "Four answers to one prompt" }
  - { t: "1:10", title: "Reference counts and shared block tables" }
  - { t: "2:30", title: "Copy-on-write, step by step" }
  - { t: "3:50", title: "Worked example: 600 MiB versus 233 MiB" }
  - { t: "5:00", title: "Beam search and the bridge to prefix caching" }
recap:
  - "With paging, several sequences can share a physical block by pointing their block tables at it, and the block carries a reference count."
  - "A sequence that must write into a shared, partly filled block first copies that one block: copy-on-write, as in fork()."
  - "For n samples of one prompt, the prompt's KV is stored once instead of n times, plus at most one copied block per branch."
  - "Beam search, whose branches fork and die every step, benefits even more than parallel sampling."
---

[Lesson 20.2](../l02-paged-kv-allocation/) replaced contiguous reservations with blocks and block tables. A block table is just a list of physical block numbers, so nothing stops two requests from listing the same block. This lesson shows when that is safe, what happens when one of them needs to write, and how much memory it saves.

## Several sequences, one prompt

**Parallel sampling** asks for n different answers to one prompt (the OpenAI-style `n` parameter, or "best of n" generation). The n sequences have identical prompts, so their prompt KV is identical: the keys and values at a position depend only on the tokens up to that position. Storing that KV n times is pure waste.

With paging, sharing is natural:

1. Prefill the prompt once, into blocks 0 to k.
2. Give each of the n sequences a block table whose first entries point to the same physical blocks 0 to k.
3. Give each physical block a **reference count**: the number of block tables that point to it. Here every prompt block has count n.

Reading needs no coordination: the attention kernel simply follows each sequence's table, and all n tables lead to the same memory. A block returns to the free pool only when its count falls to zero.

## Copy-on-write

The difficulty is writing. Decoding appends each new token's KV into the sequence's last block. If the prompt length is not a multiple of the block size, the last prompt block is **partly filled and shared**. The first sequence to write its next token there would overwrite space the others also consider theirs.

The fix is the one Unix uses after `fork()`: **copy-on-write**. Before writing into a block, check its reference count.

1. If the count is 1, the block is private: write in place.
2. If the count is above 1, allocate a fresh block, copy the shared block's filled slots into it, point this sequence's table entry at the copy, and decrement the old block's count.
3. Write the new token into the private copy.

Only that one partly filled block is ever copied. All the full prompt blocks before it stay shared for the lifetime of the requests, because nobody writes into full blocks.

<div class="keyidea">Reference counts let many sequences read one copy of a prompt's KV; copy-on-write duplicates only the single partly filled block that a sequence writes into, so sharing costs almost nothing.</div>

## Worked example: four samples of a 1,000-token prompt

Inputs: an 8B model with 128 KiB of KV per token, blocks of 16 tokens (2 MiB each), a 1,000-token prompt, n = 4 samples, and 200 generated tokens per sample.

**Without sharing.** Each sample stores its own prompt KV.

- Prompt: 4 × 1,000 × 128 KiB = 512,000 KiB = **500 MiB**.
- Generated tokens: 4 × 200 × 128 KiB = **100 MiB**.
- Total: **600 MiB**.

**With sharing and copy-on-write.**

- Prompt, stored once: 1,000 × 128 KiB = **125 MiB**.
- The prompt ends 1,000 − 62 × 16 = 8 tokens into its 63rd block, so that block is partly filled and shared. At most one 2 MiB copy per branch: 4 × 2 MiB = **8 MiB** (the last branch to write may find the count already at 1 and write in place).
- Generated tokens, private as before: **100 MiB**.
- Total: about **233 MiB**, about 2.6 times less.

The saving grows with the prompt-to-output ratio and with n. With a long document as the prompt and short answers, almost all of the memory is the shared prompt.

## Beam search and what comes next

**Beam search** keeps the k most probable partial sequences and, at every step, extends each and keeps the best k again. Branches fork from a parent and die every step. With reference counts this is cheap: a fork increments the counts of the parent's blocks, and a dead branch decrements them, freeing only blocks nobody else uses. Without sharing, each fork would copy the whole history, which is why beam search benefits even more than parallel sampling.

So far, sharing happens inside one request group: the n samples or k beams of a single prompt, alive at the same time. The next step is much bigger: sharing KV **across different requests**, including requests that arrive after the first one has finished. That is prefix caching, and it starts in the next lesson.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2309.06180">Efficient Memory Management for Large Language Model Serving with PagedAttention</a> (Kwon et al., SOSP 2023): blocks, block tables and copy-on-write; start with the fragmentation measurements.</li>
<li><span class="tag">Book</span><b>Operating Systems: Three Easy Pieces</b> (Arpaci-Dusseau and Arpaci-Dusseau): the chapters on paging, TLBs, swapping and replacement policies are the background for this whole week.</li>
</ul>
