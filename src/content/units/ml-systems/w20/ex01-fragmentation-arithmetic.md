---
course: "ml-systems"
week: 20
kind: "exercise"
order: 1
title: "Concurrency under three KV allocators"
minutes: 8
summary: "Compute how many requests fit in 20 GB of KV under maximum-length reservation, an exact-length oracle and 16-token paging, and explain why the oracle still loses in practice."
covers:
  - "Converting a KV budget into tokens and requests"
  - "Internal versus external fragmentation in numbers"
chapters:
  - { t: "0:00", title: "The question: three allocators, one GPU" }
  - { t: "1:00", title: "Capacity in tokens" }
  - { t: "2:30", title: "Reservation, oracle and paging" }
  - { t: "5:00", title: "Why the oracle loses in practice" }
  - { t: "6:30", title: "Sanity check against the paper" }
---

## The problem

This exercise practises [Lesson 20.2](../l02-paged-kv-allocation/).

A GPU has 20 GB available for KV cache, and the model stores 128 KiB of KV per token. Requests have a total length (prompt plus output) uniformly distributed between 200 and 4,000 tokens; the maximum allowed length is 8,192 tokens.

| Given | Value |
|---|---|
| KV memory | 20 GB (20 × 10⁹ bytes) |
| KV per token | 128 KiB = 131,072 bytes |
| Request length | uniform on 200 to 4,000 tokens |
| Maximum length | 8,192 tokens |
| Block size for paging | 16 tokens |

Compute the expected concurrency (requests resident at once) under:

- (a) contiguous reservation of the maximum length,
- (b) contiguous reservation of the exact final length, as if an oracle told you each request's length in advance,
- (c) paging with 16-token blocks.

Then explain why (b) is still worse than (c) in practice.

## Hints

<details class="qz"><summary>Hint 1</summary><p>First turn 20 GB into a number of tokens. Every allocator then divides that token capacity by what it charges per request.</p></details>
<details class="qz"><summary>Hint 2</summary><p>The mean of a uniform distribution on 200 to 4,000 is the midpoint. Under paging, each request is charged its length plus the average half-empty last block, (b − 1)/2 tokens.</p></details>
<details class="qz"><summary>Hint 3</summary><p>For the last part, ask two questions about the oracle: what does it need to know at admission time, and what happens to the free space when variable-size regions are released in random order? Also consider how much memory a request holds halfway through its generation under each scheme.</p></details>

## Worked solution

1. **Capacity in tokens.** Divide the KV memory by the bytes per token: 20 × 10⁹ B / 131,072 B per token ≈ **152,588 tokens**.
2. **(a) Maximum-length reservation.** Each request is charged 8,192 tokens regardless of its real length: 152,588 / 8,192 ≈ 18.6, so **18 requests**. The mean real length is (200 + 4,000) / 2 = 2,100 tokens, so each reservation is 1 − 2,100 / 8,192 ≈ 74 percent empty.
3. **(b) Exact-length oracle.** Each request is charged exactly its final length, 2,100 tokens on average: 152,588 / 2,100 ≈ 72.7, so **about 72 requests**, if memory could be packed perfectly.
4. **(c) Paging with b = 16.** Each request is charged its length plus about (16 − 1)/2 = 7.5 tokens of tail waste: 152,588 / 2,107.5 ≈ 72.4, so **about 72 requests** at final length. Steady-state concurrency is higher still. A request in mid-generation holds only the blocks for the tokens it has so far, less than its final length, so the scheduler admits on current use and preempts if growth overflows ([Week 19](../../w19/)).
5. **Why (b) loses in practice.** Two reasons.
   - It needs the final length at admission, which nobody knows: the model decides when to stop.
   - Variable-size contiguous regions fragment **externally**. As requests finish in random order, the free space becomes holes that may not fit the next reservation, even when the total free space is enough. Paging has no external fragmentation, because every block is interchangeable and any free block will do.

   So paging matches the oracle's packing without its knowledge, and beats it on fragmentation and on mid-generation footprint: **(a) 18, (b) about 72 in theory, (c) about 72 at final length and more in steady state.**

**Sanity check.** The ratio of (c) to (a) is 8,192 / 2,107.5 ≈ 3.9. The PagedAttention paper reports 2 to 4 times higher throughput than systems that reserved memory this way, which is the same order: larger batches are where the throughput comes from. A limiting case also checks out: if every request had length 8,192, all three schemes would admit 18 (8,192 tokens is exactly 512 blocks, so paging wastes nothing).

## Takeaway

What limits concurrency is not the memory size but what the allocator charges per request. Paging charges real usage plus half a block, which is as good as perfect knowledge and immune to external fragmentation.
