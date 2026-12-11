---
course: "ml-systems"
week: 20
kind: "lesson"
order: 2
title: "Fragmentation and paged KV allocation"
minutes: 8
summary: "Why does reserving contiguous KV memory per request waste most of it, and how do PagedAttention's blocks and block tables recover the lost concurrency?"
covers:
  - "Internal and external fragmentation of contiguous KV reservations"
  - "Blocks, block tables and the (b − 1)/2 waste per request"
  - "Choosing a block size, and the vAttention alternative"
chapters:
  - { t: "0:00", title: "Why early servers reserved the maximum length" }
  - { t: "1:30", title: "Internal and external fragmentation" }
  - { t: "3:00", title: "Paging the KV cache: blocks and block tables" }
  - { t: "5:00", title: "Block size: 16 versus 256 tokens" }
  - { t: "6:20", title: "vAttention: contiguous virtual, paged physical" }
  - { t: "7:20", title: "Recap" }
recap:
  - "Contiguous per-request reservation suffers internal fragmentation (unused reserved space) and external fragmentation (free holes too small for the next reservation)."
  - "PagedAttention stores KV in fixed blocks of b tokens and maps each request's logical blocks to physical blocks through a block table, like a page table."
  - "Under paging the only waste is the unfilled tail of the last block, on average (b − 1)/2 tokens per request."
  - "Smaller blocks waste less memory but cost more metadata and less efficient kernel loads; larger blocks also make prefix caching coarser."
  - "vAttention keeps KV contiguous in virtual memory and maps physical pages on demand, so unmodified kernels work without block tables."
---

[Lesson 20.1](../l01-kv-memory-big-picture/) claimed that the same 2 GiB of KV space holds 2 requests under one allocator and about 12 under another. This lesson explains both numbers. The first allocator is the one early serving systems used; the second is PagedAttention, which vLLM introduced and every major engine now follows.

## Why contiguous allocation fails

An attention kernel is simplest when a request's keys and values sit in one contiguous array. But a request's final length is unknown until it ends: the model decides when to stop. So early serving systems reserved, for each request, a contiguous region big enough for the **maximum** sequence length.

Use the entry-tier numbers from Lesson 20.1: 16,384 tokens of KV space (2 GiB at 128 KiB per token), a maximum length of 8,192 tokens, and real requests that average 1,300 tokens.

- Reserving 8,192 tokens per request admits 16,384 / 8,192 = **2** requests.
- Each reservation is 1 − 1,300 / 8,192 = **84 percent** empty on average.

That empty space inside a reservation is **internal fragmentation**: memory that is allocated but holds nothing.

A second loss appears when reservations have different sizes (for example, if a server reserves per request based on a declared limit). When requests of different sizes finish, the free space is split into holes. A new reservation may not fit into any single hole even when the total free space is enough. That is **external fragmentation**.

The vLLM authors measured that existing systems used only a fraction of their KV memory for actual token states, which is why their batch sizes stayed small.

## Paging the KV cache

**PagedAttention** (Kwon et al., SOSP 2023) applies virtual memory to the KV cache. The idea has three parts.

1. **Fixed-size blocks.** KV is stored in physical blocks of b tokens each. vLLM's default block size is 16 for most attention backends. With 128 KiB per token, one 16-token block is 2 MiB, so 2 GiB holds 1,024 physical blocks.
2. **A block table per request.** The table maps the request's logical block i (tokens 16i to 16i + 15) to a physical block number, exactly like a page table maps virtual pages to physical frames. A 1,300-token request needs ⌈1,300 / 16⌉ = 82 entries.
3. **Allocation on demand.** A new physical block is taken from the free pool only when the request's last block fills. The attention kernel follows the block table to gather keys and values from scattered physical blocks.

Because every block is the same size and any free block will do, there is no external fragmentation. The only waste is the unfilled tail of each request's last block. In the example, the 82nd block holds 1,300 − 81 × 16 = 4 tokens, so 12 slots are empty. Averaged over random lengths, the tail is half empty:

<div class="formula">waste per request ≈ (b − 1)/2 tokens &nbsp;&nbsp; versus &nbsp;&nbsp; (L_max − L_actual) under contiguous reservation</div>

With b = 16 the average waste is 7.5 tokens, about 0.6 percent of a 1,300-token request. The same 16,384-token budget now holds 16,384 / 1,307.5 ≈ **12 requests instead of 2**. The authors report 2 to 4 times higher throughput than FasterTransformer and Orca at the same latency, mostly from the larger batches this allows.

<div class="keyidea">Paging turns KV waste from "everything you reserved but did not use" into "half a block per request", which is what lets a server batch many more requests on the same memory.</div>

## Choosing the block size

Block size is a trade-off with costs on both sides.

| Block size b | Average waste per 1,300-token request | Requests in 16,384 tokens | Other effects |
|---|---|---|---|
| 16 tokens | 7.5 tokens (0.6%) | about 12.5 | longer block tables, more indirect loads in the kernel |
| 256 tokens | 127.5 tokens (9.8%) | about 11.5 | better memory access and less metadata, coarser prefix caching |

Smaller blocks waste less, but every block is one more table entry and one more indirect, possibly non-contiguous load in the attention kernel. Larger blocks give the kernel longer contiguous runs and reduce metadata, but waste more. There is a third cost that Lesson 20.5 makes concrete: prefix caching can only share **full** blocks, so a larger block makes matching coarser.

Notice how flat the concurrency column is. Going from 16 to 256 tokens loses only one request in this example, because both are tiny compared with the 84 percent lost to maximum-length reservation. The big win is paging itself; the block size is tuning.

## vAttention: the other route

**vAttention** (Prabhu et al., ASPLOS 2025) reaches the same goal differently. It keeps each request's KV contiguous in **virtual** memory and maps physical pages behind it on demand, using CUDA's virtual memory APIs. Unmodified attention kernels then see an ordinary contiguous array and need no block tables.

The trade is between where the complexity lives. PagedAttention puts indirection in the kernel and keeps allocation in the engine. vAttention keeps the kernel simple but pays page-granularity allocation cost (driver pages are larger than a 16-token block) and depends on driver behaviour. Both designs agree on the principle: allocate physical memory only as tokens arrive.

Paging has a second benefit that we have not used yet: once requests point to blocks through tables, two requests can point to the same block. That is the subject of the next lesson.

## Go deeper

<ul class="reads">
<li><span class="tag">Start here</span><a href="https://arxiv.org/abs/2309.06180">Efficient Memory Management for Large Language Model Serving with PagedAttention</a> (Kwon et al., SOSP 2023): blocks, block tables and copy-on-write; start with the fragmentation measurements.</li>
<li><span class="tag">Paper</span><b>vAttention: Dynamic Memory Management for Serving LLMs without PagedAttention</b> (Prabhu et al., ASPLOS 2025): contiguous virtual KV with on-demand physical mapping.</li>
<li><span class="tag">Paper</span><a href="https://arxiv.org/abs/2501.01005">FlashInfer: Efficient and Customizable Attention Engine for LLM Inference Serving</a> (Ye et al., MLSys 2025): block-sparse KV formats and cascade attention for shared prefixes.</li>
</ul>
