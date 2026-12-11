---
course: "ml-systems"
week: 20
kind: "exercise"
order: 3
title: "Stack distances and an LRU hit curve by hand"
minutes: 7
summary: "Compute the LRU stack distance of every access in a short sequence and read off the hit count for cache sizes 1 to 4 without simulating any cache."
covers:
  - "Computing LRU stack distances"
  - "Reading a whole hit-rate curve from one histogram"
chapters:
  - { t: "0:00", title: "The question: one sequence, four cache sizes" }
  - { t: "0:50", title: "Distances, access by access" }
  - { t: "3:30", title: "Hits from the distances alone" }
  - { t: "5:00", title: "Checking with a simulated cache" }
---

## The problem

This exercise practises [Lesson 20.7](../l07-eviction-hit-rate-curves/).

A cache holds whole blocks and evicts by LRU. The access sequence is:

<div class="formula">A B C A D B A C</div>

Compute each access's LRU stack distance (the number of distinct other blocks touched since the previous access to the same block; infinity for a first access). Then, **from the distances alone**, give the number of hits for cache sizes 1, 2, 3 and 4.

## Hints

<details class="qz"><summary>Hint 1</summary><p>For each access, look back to the previous access of the same block and count the distinct blocks in between. Repeated blocks in that window count once.</p></details>
<details class="qz"><summary>Hint 2</summary><p>An access hits in an LRU cache of size C exactly when its distance is strictly less than C. So hits(C) is the number of finite distances below C.</p></details>

## Worked solution

1. **Distances, one access at a time.**

   | Position | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
   |---|---|---|---|---|---|---|---|---|
   | Access | A | B | C | A | D | B | A | C |
   | Blocks since last use | first | first | first | B, C | first | C, A, D | D, B | A, D, B (A counted once) |
   | Distance | ∞ | ∞ | ∞ | 2 | ∞ | 3 | 2 | 3 |

   For the last access (C at position 8), the window since C at position 3 is A D B A; its distinct blocks are A, D and B, so the distance is 3.
2. **The histogram.** The finite distances are 2, 3, 2, 3: two accesses at distance 2 and two at distance 3. The four infinite ones are compulsory misses that no cache can avoid.
3. **Hits for each size** (hit if distance < C):
   - C = 1: no distance below 1, **0 hits**.
   - C = 2: no distance below 2, **0 hits**.
   - C = 3: the two accesses at distance 2, **2 hits**.
   - C = 4: all four finite distances (2, 3, 2, 3), **4 hits**.

**Sanity check.** Simulate a 3-block LRU cache directly. After A B C the cache is full; A hits (cache order, oldest first: B C A); D misses and evicts B (C A D); B misses and evicts C (A D B); A hits (D B A); C misses. That is 2 hits, as the distances predicted. The curve also has the shapes it must: it never decreases with size, and it stops at 4 hits because the other four accesses are first uses. One pass gave the whole curve, which is the point of the method.

## Takeaway

A single pass that records stack distances replaces one simulation per cache size: the hit-rate curve is just the cumulative histogram of distances, which is why the lab can compute the Mooncake curve for every size at once.
