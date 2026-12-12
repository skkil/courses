---
course: "calculus"
title: "Research Track"
tab: "Research"
order: 2
summary: "Calculus is finished mathematics, but it is the doorway to mathematics that is not. This page shows where each part of the course leads, lists questions anyone who has taken the course can state and nobody can answer, and describes the capstone."
---

<div class="callout"><p style="margin:0"><b>What research means here.</b> A first-year student is not expected to prove new theorems. The research track asks for something nearer to what working mathematicians do every day: notice a question, test it with examples and pictures, find out what is known, and explain one result so well that someone else understands it. Each week ends with a question to think about; your answers collect on the Research notes tab.</p></div>

## Where each part leads

<table class="tbl"><thead><tr><th>From this course</th><th>Leads to</th><th>The question that starts it</th></tr></thead><tbody>
<tr><td>Completeness, limits, the starred proofs (Parts 1 to 3)</td><td>Real analysis</td><td>Which functions can be integrated, and what is the right notion of "small set"?</td></tr>
<tr><td>Week 19's failures of the fundamental theorem</td><td>Lebesgue integration and measure theory</td><td>Can we define an integral for which limits and integrals always commute when the functions are bounded together?</td></tr>
<tr><td>V9, complex power series, Euler's formula</td><td>Complex analysis</td><td>Why does a function that is differentiable once in the complex sense have a convergent power series?</td></tr>
<tr><td>Fourier series (week 24)</td><td>Harmonic analysis</td><td>For which functions does the Fourier series converge at almost every point? (Carleson, 1966, for square-integrable functions.)</td></tr>
<tr><td>Part 5, the pendulum</td><td>Dynamical systems, ordinary and partial differential equations</td><td>What can be said about the long-term behaviour of a system you cannot solve?</td></tr>
<tr><td>Inverse and implicit function theorems, Stokes (Part 6)</td><td>Differential geometry and topology</td><td>What is calculus on a curved space, and what do its integrals know about the shape of the space?</td></tr>
<tr><td>The brachistochrone, Lagrange multipliers</td><td>Calculus of variations and optimization</td><td>Which curve, among infinitely many, makes a quantity smallest?</td></tr>
<tr><td>The Lean labs</td><td>Formalized mathematics</td><td>Can the whole of modern mathematics be checked by machine, and what does that change about how it is done?</td></tr>
</tbody></table>

## Open questions you can state

Each of these can be stated with what you learn in this course, and nobody knows the answer.

- **Is `$e+\pi$` irrational?** At least one of `$e+\pi$` and `$e\pi$` must be transcendental, since both being algebraic would make `$e$` and `$\pi$` roots of a polynomial with algebraic coefficients. Which one is not known.
- **Is the Euler-Mascheroni constant irrational?** It is `$\gamma=\lim_{n\to\infty}\left(1+\tfrac12+\cdots+\tfrac1n-\ln n\right)\approx 0.5772$`, the constant behind V8's rearrangement formula. Nobody has proved it is not a fraction.
- **Is `$\zeta(5)=\sum 1/n^5$` irrational?** Euler found `$\zeta(2)=\pi^2/6$` and every even value. Apéry proved in 1979 that `$\zeta(3)$` is irrational. For `$\zeta(5)$` it is open, although infinitely many odd values are known to be irrational.
- **Is `$\pi^e$` rational?** Unknown, though `$e^\pi$` is known to be transcendental (Gelfond's theorem).

A good use of week 38 is to pick one of these and find out exactly what is known about it, and why the methods that worked for the neighbouring cases fail.

## How to read further

- **The next course.** [MIT 18.100A Real Analysis](https://ocw.mit.edu/courses/18-100a-real-analysis-fall-2020) proves everything in Parts 1 to 4 again, with full rigour, and is the natural sequel to the honors track.
- **Formalization.** [Terence Tao's Lean companion to Analysis I](https://teorth.github.io/analysis/sec72) formalizes a first analysis course section by section; reading it after the Lean labs shows how a working mathematician uses Lean.
- **Finding out what is known.** Start from a good survey or textbook chapter, follow its references, and ask whether the most recent work cites a newer survey. Wikipedia is a good map and a poor source: follow its citations rather than quoting it.

## Capstone

The track ends in week 39 with an explainer: a 5 to 10 minute video on one theorem from the course, with a figure, a one-page note with the full proof, and a Lean statement. The [Projects tab](../projects/) has the details and the standard it is judged on. Good choices have a picture at their heart and a proof you can tell in ten minutes: the irrationality of `$e$`, the intermediate value theorem, Riemann's rearrangement theorem, the Basel problem by Fourier series, the volume of the n-ball, Green's theorem.
