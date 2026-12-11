---
course: "ml-systems"
week: 22
kind: "exercise"
order: 3
title: "Ring attention block size across eight nodes"
minutes: 10
summary: "Find the smallest per-device block that hides ring-attention transfers for a 70B GQA model over a 400 Gb/s network, and decide between pass-KV and pass-Q for a short follow-up turn."
covers:
  - "Applying the overlap condition n/P ≥ (h_kv/h) × F/BW"
  - "Correcting for causal masking"
  - "Comparing pass-KV and pass-Q traffic for a follow-up turn"
chapters:
  - { t: "0:00", title: "The question" }
  - { t: "1:10", title: "Setting up the overlap condition" }
  - { t: "3:30", title: "Block size, causal correction and minimum context" }
  - { t: "6:00", title: "Pass-KV or pass-Q for a 2,000-token follow-up" }
  - { t: "8:30", title: "Sanity check" }
---

## The problem

This exercise practises [Lesson 22.9](../l09-ring-attention/).

You run ring attention across 8 nodes, one GPU per ring position, connected at 400 Gb/s.

| Given | Value |
|---|---|
| Model | 70B with GQA: 64 query heads, 8 KV heads, head dimension 128, BF16 |
| Compute per GPU | 450 TFLOPS effective |
| Link | 400 Gb/s = 50 GB/s |
| Ring size P | 8 |

Answer:

1. What is the smallest per-device block n/P that hides communication?
2. What is the smallest total context at which an 8-way ring is efficient?
3. Would pass-Q be better than pass-KV for a 2,000-token follow-up turn on a 1M-token cached conversation? Quantify the traffic of each.

<div class="formula">Communication hidden when n/P ≥ (h<sub>kv</sub>/h) × F / BW</div>

## Hints

<details class="qz"><summary>Hint 1</summary><p>h<sub>kv</sub>/h is 8/64. Keep F in FLOP/s and BW in bytes per second, so F/BW is in FLOPs per byte and n/P comes out in tokens.</p></details>

<details class="qz"><summary>Hint 2</summary><p>The condition assumes a full, unmasked block pair. With a causal mask, the average block pair does about half the useful work, so the block must be about twice as long.</p></details>

<details class="qz"><summary>Hint 3</summary><p>For the follow-up, compare bytes per token (queries: h·d<sub>h</sub>·2; KV: 2·h<sub>kv</sub>·d<sub>h</sub>·2) times the number of tokens on each side.</p></details>

## Worked solution

1. **Plug in the overlap condition.** h<sub>kv</sub>/h = 1/8. F/BW = 4.5×10<sup>14</sup> / 5×10<sup>10</sup> = 9,000 FLOPs per byte. So n/P ≥ 9,000 / 8 ≈ **1,125 tokens** per device.
2. **Correct for causal masking.** On average a causal block pair does about half the work of a full one, while the transfer is the same size. Double the block: about **2,250 tokens per device**.
3. **Minimum total context.** 8 × 2,250 ≈ **18K tokens**. Below that, the 8-way ring becomes communication-bound.
4. **Bytes per token, per layer.** Queries: h × d<sub>h</sub> × 2 = 64 × 128 × 2 = 16,384 B (16 KiB). KV: 2 × h<sub>kv</sub> × d<sub>h</sub> × 2 = 2 × 8 × 128 × 2 = 4,096 B (4 KiB). Per token, KV is the smaller side.
5. **But count tokens.** Pass-KV moves the cached KV around the ring: 10<sup>6</sup> × 4 KiB ≈ 4.1 GB per layer. Pass-Q moves the new queries: 2,000 × 16 KiB ≈ 33 MB per layer. Queries alone are **about 125 times cheaper** (4.1 GB / 33 MB).
6. **Include the return trip.** Pass-Q also has to bring partial outputs (the same size as the queries, plus small softmax statistics) back to the devices that own the queries. That roughly doubles its traffic, so pass-Q is still **about 60 times cheaper** than pass-KV. **Yes, pass-Q is the right choice**, and this is exactly the case Meta's context-parallelism paper uses it for.

Sanity check: the overlap condition says long blocks hide communication because compute grows with the square of the block. The follow-up case is the opposite extreme: a 2,000-token query set against a 1M-token cache. Moving the big side would cost about 4.1 GB per layer, 82 ms at 50 GB/s, for every layer; moving the small side costs well under 2 ms. Choose the side with fewer bytes in total, not fewer bytes per token. (The original course text quoted only the 125x figure for queries; the corrected comparison above counts the returned outputs too.)

## Takeaway

Context parallelism needs blocks of a few thousand tokens over a network link, so it pays only for long prefills. Which side to move depends on token counts: pass-KV for full prefills, pass-Q when a few new tokens meet a large cached context.
