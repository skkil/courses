---
course: "ml-systems"
week: 23
kind: "exercise"
order: 1
title: "Response time of a deadline job under time slicing"
minutes: 8
summary: "Compute the worst-case response time of a 12 ms deadline job that shares a GPU by time slicing, the longest job that still meets a 33.3 ms deadline, and how a shorter slice changes that."
covers:
  - "Applying the time-slicing response formula with the ceiling"
  - "Why shorter slices do not help long jobs"
chapters:
  - { t: "0:00", title: "The question" }
  - { t: "0:50", title: "The formula and its terms" }
  - { t: "2:00", title: "Worst case for C = 12 ms" }
  - { t: "3:30", title: "The longest job that fits, with the ceiling" }
  - { t: "6:00", title: "A shorter slice, and the sanity check" }
---

## The problem

A latency-critical (LC) job has an exclusive execution time C = 12 ms. It shares a GPU with one best-effort process under equal time slicing ([Lesson 23.3](../l03-time-slicing-stream-priorities/)).

| Quantity | Value |
|---|---|
| Slice length q | 2 ms |
| Context-switch cost δ | 0.05 ms |
| Deadline D | 33.3 ms |

Use the response-time model:

<div class="formula">R ≈ u + C + (⌈C/q⌉ − 1)(q + 2δ) + δ</div>

where u, between 0 and q, is the residual of the best-effort slice in progress when the LC job arrives.

Produce:

- (a) the worst-case response time for C = 12 ms;
- (b) the largest C that meets the 33.3 ms deadline in the worst case;
- (c) the same largest C with q = 0.5 ms, and one sentence on what the change shows.

## Hints

<details class="qz"><summary>Hint 1</summary><p>The worst case is the largest residual: the LC job arrives just as a best-effort slice starts, so u = q.</p></details>

<details class="qz"><summary>Hint 2</summary><p>For C a multiple of q, the formula is linear in C. Solve the linear version first, then check the answer with the ceiling, because one extra slice adds a whole best-effort slice plus two switches.</p></details>

<details class="qz"><summary>Hint 3</summary><p>Group values of C by the number of slices n = ⌈C/q⌉. Within one group R = C + constant, so the largest feasible C in a group is either the group's upper end or the point where R reaches D.</p></details>

## Worked solution

1. **Worst-case response for C = 12 ms.** We take u = q = 2 ms (Hint 1). The job needs ⌈12/2⌉ = 6 slices of its own. Between them sit 5 best-effort slices, each costing q + 2δ = 2.1 ms. One more switch brings the job in.

   R = 2 + 12 + 5 × 2.1 + 0.05 = 24.55 ms, so **R ≈ 24.6 ms**, about 2.05 times C.

2. **Linear estimate of the largest C (q = 2 ms).** For C a multiple of q, ⌈C/q⌉ = C/q, so R = q + C + (C/q − 1)(q + 2δ) + δ = 2 + C + 1.05C − 2.1 + 0.05 = 2.05C − 0.05. Setting R ≤ 33.3 gives C ≤ 16.27 ms. This is only an estimate, because it ignores the jump at each new slice.

3. **Exact answer with the ceiling (q = 2 ms).** Group C by the number of slices n:
   - n = 8 (14 < C ≤ 16): R = 2 + C + 7 × 2.1 + 0.05 = C + 16.75. R ≤ 33.3 needs C ≤ 16.55, so the whole group fits; C = 16 gives R = 32.75 ms.
   - n = 9 (16 < C ≤ 18): R = 2 + C + 8 × 2.1 + 0.05 = C + 18.85 > 34.85 ms, which misses.

   So the **largest C is 16.0 ms**. A job of 16.2 ms, which the linear estimate allows, needs a ninth slice and misses (R ≈ 35.05 ms).

4. **The same with q = 0.5 ms.** Now each gap costs q + 2δ = 0.6 ms and u = 0.5 ms. The linear version is R = 0.5 + C + (2C − 1) × 0.6 + 0.05 = 2.2C − 0.05, giving C ≤ 15.16 ms. With the ceiling:
   - n = 30 (14.5 < C ≤ 15): R = 0.5 + C + 29 × 0.6 + 0.05 = C + 17.95, so C = 15 gives 32.95 ms, which fits.
   - n = 31 (15 < C ≤ 15.5): R = C + 18.55 > 33.55 ms, which misses.

   So the **largest C is 15.0 ms**. The shorter slice lowered the limit, because a long job now pays many more switches (59 for C = 15 ms at q = 0.5 ms, against 15 for C = 16 ms at q = 2 ms).

Sanity check. For C ≫ q the formula tends to 2C, which would allow C up to about 33.3 / 2 = 16.7 ms. Our answers, 16.0 and 15.0 ms, sit just below that, and the gap grows with the number of switches, as it should. A limiting case also checks out: with δ = 0, both slice lengths give R ≈ 2C, and the difference between them disappears.

## Takeaway

Time slicing makes a long job take about twice its exclusive time, and shorter slices only help short jobs, whose response is dominated by the initial wait u. When a deadline is tight, use the ceiling: a job just past a slice boundary pays a whole extra best-effort slice.
