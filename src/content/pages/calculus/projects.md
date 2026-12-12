---
course: "calculus"
title: "Projects"
tab: "Projects"
order: 1
summary: "Thirteen short visual projects and eight Lean labs. Each one is a single sitting, ends in something you would be proud to show, and is designed to run in a workspace inside this site."
scripts: true
---

This course has no programming project. Its projects are short and mathematical: each **visual project** takes one striking idea, turns it into a figure of publication quality, and explains it in a one-page note with a precise statement and a proof. Each **Lean lab** has you state and prove a small theorem in Lean 4, the language research mathematicians use to check proofs by machine.

<div class="callout"><p style="margin:0"><b>The workspace.</b> Every project is written to be done entirely inside this site, in a workspace that is being built. Until it opens, each project names free tools that do the same job today (Desmos, GeoGebra, the explorers on this page, the Typst web app, and the Lean web editor), and you check your work against the worked solution and the standard below.</p></div>

## At a glance

<table class="tbl"><thead><tr><th></th><th>Project A · visual projects</th><th>Project B · Lean labs</th></tr></thead><tbody>
<tr><td>What you make</td><td>A figure and a one-page note per project</td><td>A Lean file that builds, per lab</td></tr>
<tr><td>Count and size</td><td>13 projects, 2 to 4 hours each</td><td>8 labs, 1 to 3 hours each</td></tr>
<tr><td>Weeks</td><td>0, 3, 6, 11, 14, 17, 19, 20, 22, 24, 26, 29, 32</td><td>1, 5, 12, 19, 25, 31, 36, 38</td></tr>
<tr><td>Tools</td><td>Graph panel and explorers; note editor</td><td>Lean 4 with Mathlib</td></tr>
<tr><td>Track</td><td>Everyone</td><td>Optional in the main track, required in honors</td></tr>
<tr><td>Done well means</td><td>The picture is right and clear, the theorem is stated exactly, and the proof is complete</td><td>The file builds with no <code>sorry</code> and the theorem says what it should</td></tr>
</tbody></table>

## How a project runs in the workspace

The workspace has four parts. Each project below says which ones it uses.

<table class="tbl"><thead><tr><th>Part</th><th>What it gives you</th><th>Until it opens</th></tr></thead><tbody>
<tr><td>Graph panel</td><td>A graphing canvas in the page, with the project's functions and sliders already set up, a zoom control, and a <b>Save frame</b> button that stores the picture as SVG and PNG together with a small settings file (every parameter, the window and the colours)</td><td>Desmos for the plane, GeoGebra for three dimensions. Save the share link as your settings.</td></tr>
<tr><td>Explorers</td><td>Purpose-built views for pictures that general graphing tools draw badly: Newton's method in the complex plane, rearranging a series, Taylor series with their complex disk, and Fourier sums and epicycles. Same <b>Save frame</b> button.</td><td>The four explorers on this page already work. Each has <b>Save PNG</b> and <b>Copy settings</b>.</td></tr>
<tr><td>Note editor</td><td>A one-page template (title, statement, figure, proof, Extend) with live math preview and export to PDF. Figures saved from the graph panel drop straight in.</td><td>The <a href="https://typst.app">Typst web app</a> or LaTeX, with the same template headings.</td></tr>
<tr><td>Lean workspace</td><td>Lean 4 and Mathlib running on the server, pinned to the version the labs were written for, with the lab's template open and its theorem statements locked.</td><td>The <a href="https://live.lean-lang.org/">Lean 4 web editor</a>. Paste the template, keep the statements unchanged.</td></tr>
</tbody></table>

**Submitting.** In the workspace you press Submit on the project page. A visual project sends the saved figure, its settings file, the note as PDF and its source, and your Extend answer. A Lean lab sends the `.lean` file. Some checks run at once and the rest are judged against the standard below. You can resubmit as often as you like, and the newest version counts.

**Automatic checks.**

- **Figure:** the settings file redraws the figure you submitted, so the picture is reproducible; the figure has labelled axes and stays readable at the width of one page column.
- **Note:** it compiles, fits on one page, and has the four template sections; every figure it cites was saved from the workspace.
- **Lean:** the file builds against the pinned Mathlib; it contains no `sorry` and no new `axiom`; `#print axioms` for the main theorem shows only `propext`, `Classical.choice` and `Quot.sound`; and the theorem statement is exactly the template's.
- **Short answers:** where a project asks a question with one answer (a number, a yes or no), the answer is checked directly.

**Judged against the standard.** Whether the mathematics is right and the writing is clear cannot be checked by machine. In the workspace these are reviewed by a grader with the rubric below, and in the honors track also by a classmate. Today, compare your work with the worked solution and the rubric yourself.

## The standard

Every visual project is judged on five points, each pass or redo.

1. **Correct mathematics.** The statement is exact, its hypotheses are all there, and the proof or derivation has no gap.
2. **A clear figure.** One idea per figure; labelled axes and units; colours that survive printing in grey; no clutter. A reader understands it before reading the caption.
3. **Tight writing.** One page at most. Statement first, then the picture, then the proof. Every symbol is defined before it is used.
4. **Reproducible.** The settings file (or share link) redraws the figure exactly.
5. **The Extend question answered.** Each project ends with a question that goes one step further; answer it in a short paragraph.

Every Lean lab is judged on two: it builds with no `sorry`, and the theorem statement is unchanged.

## Project A · visual projects

### V1 Zoom to linearity (week 0)

**Idea.** A function is differentiable at a point exactly when its graph looks more and more like a straight line as you zoom in there.

**Picture.** A three-panel figure: one function that straightens, one with a corner, one that never settles, each at three zoom levels around the same point.

**In the workspace.** The graph panel opens with the five functions `$x^2$`, `$\sin x$`, `$\lvert x\rvert$`, `$x^{1/3}$` and `$x\sin(1/x)$` (with value 0 at 0), and a zoom slider that keeps the window square around the chosen point.

**You submit.** The figure with its settings, a half-page note that says for each function whether it is differentiable at 0 and why the picture shows it, and the Extend answer.

**Checked by.** The automatic figure and note checks; the five yes or no answers checked directly; the rest against the standard.

**Today.** Desmos, zooming with the mouse wheel or by setting the window by hand.

**Extend.** Find a function that is differentiable at 0 but whose graph near 0 crosses its tangent line infinitely often.

<details class="qz"><summary>Worked solution</summary><p><code>$x^2$</code> and <code>$\sin x$</code> straighten into the lines <code>$y=0$</code> and <code>$y=x$</code>: both are differentiable at 0. <code>$\lvert x\rvert$</code> keeps a corner at every zoom, because the difference quotient is 1 from the right and <code>$-1$</code> from the left. <code>$x^{1/3}$</code> straightens into a vertical line, so it has a tangent line but no finite slope: the quotient <code>$h^{-2/3}$</code> grows without bound, and it is not differentiable. <code>$x\sin(1/x)$</code> is continuous at 0 (it is squeezed between <code>$\pm\lvert x\rvert$</code>) but never settles: its quotient is <code>$\sin(1/h)$</code>, which has no limit. Extend: <code>$x^2\sin(1/x)$</code> (with value 0 at 0) has derivative 0 at 0, since its quotient <code>$h\sin(1/h)$</code> tends to 0, yet it changes sign infinitely often near 0, so it crosses the tangent line <code>$y=0$</code> infinitely often.</p></details>

### V2 The epsilon-delta game (week 3)

**Idea.** The definition of a limit is a game: a challenger picks a horizontal band of half-width `$\varepsilon$` around `$L$`, and you must answer with a window of half-width `$\delta$` around `$a$` whose part of the graph stays inside the band.

**Picture.** The graph of `$f(x)=x^2$` near `$a=2$` with the band and your window drawn, for three shrinking values of `$\varepsilon$`.

**In the workspace.** Sliders for `$\varepsilon$` and `$\delta$`; the window turns red when part of the graph leaves the band.

**You submit.** The figure, a note with a full proof that `$x^2\to 4$` as `$x\to 2$` and a formula for `$\delta$` in terms of `$\varepsilon$`, and the Extend answer.

**Checked by.** Your formula for `$\delta$` is tested on many values of `$\varepsilon$`; the rest against the standard.

**Today.** Desmos with two sliders and shaded regions.

**Extend.** Draw the game for `$\sin(1/x)$` at 0 with any proposed `$L$`, and show the challenger wins with `$\varepsilon = 1/2$`.

<details class="qz"><summary>Worked solution</summary><p>Given <code>$\varepsilon>0$</code>, let <code>$\delta=\min(1,\varepsilon/5)$</code>. If <code>$0&lt;\lvert x-2\rvert&lt;\delta$</code> then <code>$\lvert x-2\rvert&lt;1$</code>, so <code>$1&lt;x&lt;3$</code> and <code>$\lvert x+2\rvert&lt;5$</code>. Hence <code>$\lvert x^2-4\rvert=\lvert x-2\rvert\,\lvert x+2\rvert&lt;5\delta\le\varepsilon$</code>. The first restriction, <code>$\delta\le 1$</code>, is what lets you bound the factor <code>$\lvert x+2\rvert$</code>. Extend: every window around 0 contains points <code>$1/(\pi/2+2k\pi)$</code> where <code>$\sin(1/x)=1$</code> and points where it equals <code>$-1$</code>. Both cannot lie within <code>$1/2$</code> of the same <code>$L$</code>, since they are 2 apart.</p></details>

### V3 Smooth, kinked and nowhere smooth (week 6)

**Idea.** Continuity does not imply smoothness, and the gap is enormous: there are continuous functions with no tangent line anywhere.

**Picture.** Three columns of zooms: a smooth function, a function with one kink, and a partial sum of the Weierstrass function `$W(x)=\sum_{n\ge 0} a^n\cos(b^n\pi x)$` with `$a=1/2$` and `$b=3$`, which looks equally rough at every zoom.

**In the workspace.** The graph panel with the partial sum up to a chosen number of terms, and a zoom that rescales the vertical axis to match.

**You submit.** The figure, a note proving that `$W$` is continuous (the terms are bounded by a convergent geometric series, so the sum converges uniformly) and explaining in words why each new term adds wiggles faster than zooming can flatten them, and the Extend answer.

**Today.** Desmos, using its sum notation for the partial sums.

**Extend.** Why does the zoom look the same at every scale? Write `$W(x/3)$` in terms of `$W(x)$`.

<details class="qz"><summary>Worked solution</summary><p>Each term satisfies <code>$\lvert a^n\cos(b^n\pi x)\rvert\le 2^{-n}$</code> and <code>$\sum 2^{-n}$</code> converges, so by the Weierstrass M-test (week 23; here a direct estimate of the tail is enough) the partial sums converge uniformly and the limit of continuous functions is continuous. The <code>$n$</code>-th term has slope of size about <code>$(ab)^n\pi=(3/2)^n\pi$</code>, which grows, so difference quotients over short intervals do not settle; Hardy proved in 1916 that <code>$W$</code> is nowhere differentiable whenever <code>$0&lt;a&lt;1$</code> and <code>$ab\ge 1$</code>. Extend: <code>$W(x/3)=\cos(\pi x/3)+\tfrac12 W(x)$</code>, because shifting the index by one turns <code>$b^n x/3$</code> into <code>$b^{n-1}x$</code>. So shrinking the horizontal scale by 3 shrinks the vertical scale by 2, apart from one smooth term.</p></details>

### V4 Newton's method in the complex plane (week 11)

**Idea.** Newton's method finds roots by following tangent lines. Run it on `$z^3=1$` from every starting point in the complex plane and colour each point by the root it reaches: the borders between colours are a fractal.

**Picture.** The basins of the three cube roots of 1, shaded by how many steps convergence took, with the roots marked.

**In the workspace.** The explorer below, with the Newton map `$N(z)=z-\dfrac{z^3-1}{3z^2}$`, a zoom and pan, and the number of iterations.

**You submit.** One full view and one zoom on a border point, with settings; a note that derives `$N$`, proves quadratic convergence near a simple root (week 11), and explains the three-fold symmetry; and the Extend answer.

**Today.** The explorer below.

**Extend.** For `$p(z)=z^3-2z+2$`, show that Newton's method started at 0 never converges: compute `$N(0)$` and `$N(1)$`.

<div class="explorer" data-explorer="newton"></div>

<details class="qz"><summary>Worked solution</summary><p>Newton's step is <code>$z\mapsto z-p(z)/p'(z)$</code>; with <code>$p(z)=z^3-1$</code> this is <code>$N(z)=(2z^3+1)/(3z^2)$</code>. Rotating by <code>$\omega=e^{2\pi i/3}$</code> commutes with <code>$N$</code> (<code>$N(\omega z)=\omega N(z)$</code> since <code>$\omega^3=1$</code>), which is why the picture has three-fold symmetry and each basin is a rotation of the others. Near a simple root <code>$r$</code>, Taylor's theorem gives <code>$N(z)-r=\tfrac{p''(r)}{2p'(r)}(z-r)^2+O((z-r)^3)$</code>, so the error is squared at each step. The borders are the Julia set of <code>$N$</code>; a theorem of complex dynamics says it is the boundary of every basin at once, so near any border point all three colours appear. Extend: <code>$N(z)=z-(z^3-2z+2)/(3z^2-2)$</code> gives <code>$N(0)=1$</code> and <code>$N(1)=0$</code>, a cycle of period 2. Since <code>$N'(0)=p(0)p''(0)/p'(0)^2=0$</code>, the cycle attracts: a whole region of starting points near 0 never reaches a root.</p></details>

### V5 Watching the area accumulate (week 14)

**Idea.** The accumulation function `$F(x)=\int_0^x f(t)\,dt$` grows exactly as fast as `$f$` is tall: that is the first half of the fundamental theorem.

**Picture.** Two stacked panels: the graph of `$f$` with the area up to `$x$` shaded (positive and negative parts in different colours), and below it the graph of `$F$` traced as `$x$` moves, with the tangent to `$F$` whose slope is `$f(x)$`.

**In the workspace.** The graph panel with a moving point `$x$`, a choice of `$f$`, and an animation saved as a short sequence of frames.

**You submit.** A still figure at three values of `$x$`, a note that states and proves part 1 of the fundamental theorem for continuous `$f$`, and the Extend answer.

**Today.** Desmos, using its integral notation with a slider for `$x$`.

**Extend.** Take `$f$` to be 0 for `$t<1$` and 1 for `$t\ge 1$`. Draw `$F$`. Where is it not differentiable, and which hypothesis of the theorem fails there?

<details class="qz"><summary>Worked solution</summary><p>For <code>$h\ne 0$</code>, <code>$\frac{F(x+h)-F(x)}{h}-f(x)=\frac1h\int_x^{x+h}(f(t)-f(x))\,dt$</code>. Given <code>$\varepsilon>0$</code>, continuity gives <code>$\delta$</code> with <code>$\lvert f(t)-f(x)\rvert&lt;\varepsilon$</code> when <code>$\lvert t-x\rvert&lt;\delta$</code>, so for <code>$0&lt;\lvert h\rvert&lt;\delta$</code> the right side is at most <code>$\varepsilon$</code> in absolute value. Hence <code>$F'(x)=f(x)$</code>. Extend: <code>$F(x)=\max(0,x-1)$</code>, a ramp with a corner at 1. Its one-sided derivatives there are 0 and 1, the values of <code>$f$</code> on each side; <code>$f$</code> is not continuous at 1, which is the hypothesis that fails.</p></details>

### V6 Gabriel's horn (week 17)

**Idea.** Rotating `$y=1/x$` for `$x\ge 1$` about the `$x$`-axis gives a solid with finite volume and infinite surface area.

**Picture.** A shaded 3D rendering of the horn, cut off at a large `$x$`, with two small plots beside it: the volume and the area up to `$x=R$` as functions of `$R$`.

**In the workspace.** A 3D graph panel with the surface of revolution already set up and a slider for the cut-off `$R$`.

**You submit.** The figure, a note computing both improper integrals and proving that the area diverges by comparison, and the Extend answer.

**Checked by.** The volume, entered as a number, is checked directly.

**Today.** GeoGebra 3D for the surface; Desmos for the two plots.

**Extend.** The horn holds `$\pi$` units of paint but its surface cannot be painted. Explain why this is not a contradiction.

<details class="qz"><summary>Worked solution</summary><p>By disks, <code>$V=\pi\int_1^\infty x^{-2}\,dx=\pi\lim_{R\to\infty}(1-1/R)=\pi$</code>. The surface area is <code>$A=2\pi\int_1^\infty \frac1x\sqrt{1+x^{-4}}\,dx$</code>; since <code>$\sqrt{1+x^{-4}}\ge 1$</code>, <code>$A\ge 2\pi\int_1^R dx/x=2\pi\ln R\to\infty$</code>. Extend: paint has thickness, and a layer of any fixed thickness on the surface would need infinite volume. Filling the horn puts a coat whose thickness shrinks to 0 down the tube, which the finite volume allows. Area and volume scale differently, and the horn's radius shrinks fast enough for one and not the other.</p></details>

### V7 The devil's staircase (week 19)

**Idea.** The Cantor function rises from 0 to 1, is continuous, and has derivative 0 everywhere off a set of total length zero. So `$\int_0^1 F'$` is 0 while `$F(1)-F(0)$` is 1.

**Picture.** The first six stages of the construction overlaid in fading colours, converging to the staircase, with the removed middle thirds marked on the axis.

**In the workspace.** The graph panel with the stages drawn by a recursive definition and a slider for the stage.

**You submit.** The figure, a note that defines the Cantor function as a uniform limit, proves it is continuous and increasing, computes the total length of the removed intervals, and says exactly which hypothesis of the fundamental theorem fails; and the Extend answer. This is also the week 19 research milestone.

**Today.** Desmos with the stages entered as piecewise functions, or GeoGebra's recursive definitions.

**Extend.** What is the length of the graph of the Cantor function?

<details class="qz"><summary>Worked solution</summary><p>Let <code>$F_0(x)=x$</code> and let <code>$F_{n+1}$</code> equal <code>$\tfrac12F_n(3x)$</code> on <code>$[0,\tfrac13]$</code>, <code>$\tfrac12$</code> on <code>$[\tfrac13,\tfrac23]$</code>, and <code>$\tfrac12+\tfrac12F_n(3x-2)$</code> on <code>$[\tfrac23,1]$</code>. Each <code>$F_n$</code> is continuous and increasing, and <code>$\sup\lvert F_{n+1}-F_n\rvert\le\tfrac12\sup\lvert F_n-F_{n-1}\rvert$</code>, so the sequence converges uniformly to a continuous increasing <code>$F$</code>. The removed intervals have total length <code>$\sum_{n\ge 0}2^n/3^{n+1}=1$</code>, and <code>$F$</code> is constant on each, so <code>$F'=0$</code> there. The fundamental theorem in the form <code>$\int_a^b F'=F(b)-F(a)$</code> needs <code>$F$</code> differentiable at every point with integrable derivative; <code>$F$</code> is not differentiable on the Cantor set. Extend: the graph has length 2. The arc goes up 1 and across 1, and the flat steps cover all the horizontal length while the rises happen over a set of length zero, so the length is the largest possible for an increasing path, the sum of the two.</p></details>

### V8 Rearranging a series to hit any target (week 20)

**Idea.** The alternating harmonic series `$1-\tfrac12+\tfrac13-\tfrac14+\cdots$` sums to `$\ln 2$`, but by reordering its terms you can make it converge to any number you like.

**Picture.** The partial sums of the rearranged series zig-zagging around a chosen target, with the original series' partial sums for comparison.

**In the workspace.** The explorer below: pick a target, and it takes positive terms until the sum passes the target, then negative terms until it falls below, and so on.

**You submit.** Figures for two targets, a note proving Riemann's rearrangement theorem for this series, and the Extend answer.

**Checked by.** The Extend value is checked directly.

**Today.** The explorer below.

**Extend.** Rearrange as two positive terms, then one negative, repeated: `$1+\tfrac13-\tfrac12+\tfrac15+\tfrac17-\tfrac14+\cdots$`. The explorer's pattern mode shows the sum. What is it exactly?

<div class="explorer" data-explorer="rearrange"></div>

<details class="qz"><summary>Worked solution</summary><p>The positive terms <code>$1,\tfrac13,\tfrac15,\ldots$</code> and the negative terms <code>$-\tfrac12,-\tfrac14,\ldots$</code> each sum to infinity in absolute value, while the terms tend to 0. Given a target <code>$T$</code>, take positive terms until the partial sum first exceeds <code>$T$</code>, then negative terms until it first drops below, and repeat. Each stage is possible because each half diverges, every term is used, and after each switch the distance to <code>$T$</code> is at most the size of the last term used, which tends to 0. So the rearrangement converges to <code>$T$</code>. Extend: with <code>$p$</code> positive terms then <code>$q$</code> negative terms repeated, the sum is <code>$\ln 2+\tfrac12\ln(p/q)$</code>, because the partial sums of the harmonic series behave like <code>$\ln n+\gamma$</code>. For <code>$p=2$</code>, <code>$q=1$</code> this is <code>$\tfrac32\ln 2\approx 1.0397$</code>.</p></details>

### V9 Why Taylor series stop working (week 22)

**Idea.** The function `$1/(1+x^2)$` is smooth on the whole real line, yet its Taylor series at 0, `$1-x^2+x^4-\cdots$`, diverges for `$\lvert x\rvert>1$`. The reason is invisible on the real line: in the complex plane the function blows up at `$\pm i$`, at distance 1 from 0.

**Picture.** Two panels. On the left, the function and its Taylor polynomials of increasing degree, hugging it inside `$(-1,1)$` and peeling away outside. On the right, the complex plane with the poles `$\pm i$` and the disk of convergence around the chosen centre.

**In the workspace.** The explorer below, with the degree and the centre `$a$` as sliders.

**You submit.** The figure at centre 0 and at another centre, a note that finds the radius of convergence at 0 by the ratio test and explains the complex picture, and the Extend answer.

**Checked by.** The radius at your second centre is checked directly.

**Today.** The explorer below.

**Extend.** The function `$e^{-1/x^2}$` (0 at 0) has every derivative equal to 0 at 0, so its Taylor series is 0. What does this say about the relation between smooth and analytic, and why does the complex picture not rescue it?

<div class="explorer" data-explorer="taylor"></div>

<details class="qz"><summary>Worked solution</summary><p>For <code>$\lvert x\rvert&lt;1$</code>, <code>$1/(1+x^2)=\sum_k(-1)^kx^{2k}$</code> is a geometric series with ratio <code>$-x^2$</code>; for <code>$\lvert x\rvert\ge 1$</code> its terms do not tend to 0, so it diverges. The radius of a power series of a rational function is the distance from the centre to the nearest complex pole (a theorem of complex analysis, week 38); the poles are <code>$\pm i$</code>, so at centre <code>$a$</code> the radius is <code>$\sqrt{1+a^2}$</code>. Extend: <code>$e^{-1/x^2}$</code> is smooth on the real line but equals its Taylor series only at 0, so it is not analytic there. In the complex plane, along the imaginary axis <code>$e^{-1/z^2}=e^{1/y^2}$</code> blows up as <code>$y\to 0$</code>: the function is not even continuous at 0 as a complex function, so no disk around 0 can work.</p></details>

### V10 Drawing with circles (week 24)

**Idea.** Any closed curve can be drawn by a chain of rotating circles, each spinning at a whole-number speed: this is the Fourier series of the curve. At a jump, the partial sums always overshoot by about 9 percent of the jump, however many terms you take.

**Picture.** Two panels. On the left, a chain of epicycles drawing a closed curve with a chosen number of circles. On the right, partial sums of the square wave with the overshoot measured.

**In the workspace.** The explorer below, with the number of terms and a choice of curve.

**You submit.** The figure, a note that computes the Fourier coefficients of the square wave, states the convergence theorem at points of continuity and at jumps, and measures the Gibbs overshoot; and the Extend answer.

**Checked by.** Your measured overshoot is checked directly, to two decimal places.

**Today.** The explorer below.

**Extend.** Show that the overshoot tends to `$\tfrac{2}{\pi}\int_0^\pi\frac{\sin t}{t}\,dt-1\approx 0.179$` for a jump from `$-1$` to `$1$`.

<div class="explorer" data-explorer="fourier"></div>

<details class="qz"><summary>Worked solution</summary><p>The square wave equal to <code>$-1$</code> on <code>$(-\pi,0)$</code> and <code>$1$</code> on <code>$(0,\pi)$</code> is odd, so only sine terms appear, with <code>$b_n=\frac2\pi\int_0^\pi\sin nx\,dx$</code>, which is <code>$\frac{4}{n\pi}$</code> for odd <code>$n$</code> and 0 for even <code>$n$</code>. The partial sums converge to the wave at points of continuity and to the average 0 at the jumps. The partial sum <code>$S_N$</code> with the odd terms up to <code>$2N-1$</code> has its first peak at <code>$x=\pi/(2N)$</code>, and <code>$S_N(\pi/(2N))\to\frac2\pi\int_0^\pi\frac{\sin t}{t}\,dt\approx 1.179$</code>, because the sum is a Riemann sum for that integral. The overshoot 0.179 is about 9 percent of the jump of 2, and it never shrinks; it only moves closer to the jump. For a closed curve <code>$z(t)$</code> in the complex plane, <code>$z(t)=\sum_k c_ke^{ikt}$</code>, and each term is a circle of radius <code>$\lvert c_k\rvert$</code> turning <code>$k$</code> times per lap.</p></details>

### V11 Slope fields and the pendulum (week 26)

**Idea.** The pendulum equation `$\theta''=-\sin\theta$` cannot be solved in elementary functions, but its whole behaviour is visible in one picture of the phase plane.

**Picture.** The phase portrait in the `$(\theta,\omega)$` plane: closed orbits for swinging, wavy lines for spinning over the top, and the separatrix between them.

**In the workspace.** The graph panel with the energy level curves `$\tfrac12\omega^2-\cos\theta=E$` and a slider for `$E$`.

**You submit.** The figure, a note that derives conservation of energy from the equation, finds the separatrix, and explains why a small swing has period close to `$2\pi$`; and the Extend answer.

**Today.** Desmos, which draws the level curves as implicit equations.

**Extend.** How much longer than `$2\pi$` is the period of a swing that starts at rest at `$\theta_0=\pi/2$`?

<details class="qz"><summary>Worked solution</summary><p>Multiply <code>$\theta''+\sin\theta=0$</code> by <code>$\theta'$</code>: the result is the derivative of <code>$\tfrac12\theta'^2-\cos\theta$</code>, so this energy is constant along solutions and orbits lie on its level curves. The separatrix is the level <code>$E=1$</code>, the energy of balancing upside down: <code>$\omega=\pm2\cos(\theta/2)$</code>. Below it orbits are closed (swinging); above it they wrap around (spinning). For small swings <code>$\sin\theta\approx\theta$</code> and the motion is <code>$\theta_0\cos t$</code>, of period <code>$2\pi$</code>. Extend: the exact period is <code>$4K(\sin(\theta_0/2))$</code> with <code>$K$</code> the complete elliptic integral of the first kind. For <code>$\theta_0=\pi/2$</code> it is about 7.416, roughly 18 percent longer than <code>$2\pi\approx 6.283$</code>.</p></details>

### V12 Contour maps, gradients and Lagrange (week 29)

**Idea.** On a contour map the gradient points straight uphill, perpendicular to the contours. At the highest point of a path, the path runs along a contour, so the gradients of the height and of the constraint are parallel: that is the method of Lagrange multipliers.

**Picture.** Contours of `$f(x,y)=x+2y$`, the constraint circle `$x^2+y^2=1$`, gradient arrows of both functions at several points of the circle, and the point of tangency marked.

**In the workspace.** The graph panel with contours, a gradient field, and a point you drag around the constraint curve.

**You submit.** The figure, a note that proves the gradient is perpendicular to level curves, solves the problem with a multiplier, and explains what the multiplier measures; and the Extend answer.

**Checked by.** The maximum value is checked directly.

**Today.** Desmos for contours and arrows, or GeoGebra.

**Extend.** If the constraint becomes `$x^2+y^2=c$`, how fast does the maximum change with `$c$` at `$c=1$`? Compare with `$\lambda$`.

<details class="qz"><summary>Worked solution</summary><p>If <code>$\gamma(t)$</code> runs along a level curve of <code>$g$</code>, then <code>$g(\gamma(t))$</code> is constant, so <code>$\nabla g\cdot\gamma'=0$</code> by the chain rule: the gradient is perpendicular to the curve. At a constrained maximum <code>$f(\gamma(t))$</code> has derivative 0, so <code>$\nabla f\cdot\gamma'=0$</code> too, and in the plane both gradients are parallel: <code>$\nabla f=\lambda\nabla g$</code>. Here <code>$(1,2)=\lambda(2x,2y)$</code> with <code>$x^2+y^2=1$</code> gives <code>$(x,y)=(1,2)/\sqrt5$</code>, maximum <code>$\sqrt5$</code>, and <code>$\lambda=\sqrt5/2$</code>. Extend: the maximum on <code>$x^2+y^2=c$</code> is <code>$\sqrt{5c}$</code>, whose derivative at <code>$c=1$</code> is <code>$\sqrt5/2=\lambda$</code>. The multiplier is the rate at which the best value improves as the constraint is relaxed.</p></details>

### V13 The Jacobian stretches area, and the n-ball (week 32)

**Idea.** A change of variables stretches small squares into small parallelograms, and the Jacobian determinant is the stretch factor. Using it in every dimension gives the volume of the unit ball, which is largest in dimension 5 and then shrinks to 0.

**Picture.** Two panels. On the left, a square grid and its image under the polar map, with one small cell and its image shaded. On the right, the volume of the unit ball in dimension `$n$` plotted for `$n=1$` to 20.

**In the workspace.** The graph panel with the grid map and a list plot.

**You submit.** The figure, a note that derives `$dA=r\,dr\,d\theta$` from the Jacobian, computes `$\int e^{-x^2}dx=\sqrt\pi$`, and uses it to find `$V_n=\pi^{n/2}/\Gamma(n/2+1)$`; and the Extend answer.

**Checked by.** The dimension of largest volume is checked directly.

**Today.** Desmos, which evaluates `$(n/2)!$` for half-integers, or GeoGebra.

**Extend.** What fraction of the volume of the unit ball in dimension 100 lies within 0.05 of its surface?

<details class="qz"><summary>Worked solution</summary><p>The polar map <code>$(r,\theta)\mapsto(r\cos\theta,r\sin\theta)$</code> has Jacobian matrix with determinant <code>$r$</code>, so <code>$dA=r\,dr\,d\theta$</code>. Then <code>$\left(\int e^{-x^2}dx\right)^2=\int_0^{2\pi}\int_0^\infty e^{-r^2}r\,dr\,d\theta=\pi$</code>. Computing <code>$\int_{\mathbb{R}^n}e^{-\lvert x\rvert^2}dx=\pi^{n/2}$</code> once as a product and once in shells of radius <code>$r$</code> and area <code>$nV_nr^{n-1}$</code> gives <code>$V_n=\pi^{n/2}/\Gamma(n/2+1)$</code>. The ratio <code>$V_n/V_{n-2}=2\pi/n$</code> is above 1 for <code>$n\le 6$</code> and below after; comparing odd and even neighbours, the largest value is <code>$V_5=8\pi^2/15\approx 5.264$</code>. Extend: the inner ball of radius 0.95 has fraction <code>$0.95^{100}\approx 0.006$</code> of the volume, so about 99.4 percent lies within 0.05 of the surface.</p></details>

## Project B · Lean labs

Lean labs use Lean 4 with Mathlib. In each, the template gives the theorem statements with `sorry` in place of the proofs, and you replace every `sorry`. Mathematics in Lean by Avigad and Massot (linked in Resources) is the companion text.

<div class="callout"><p style="margin:0"><b>A note on names.</b> Mathlib grows every week, and lemmas are sometimes renamed. The workspace pins one Mathlib version so the templates always build. In the web editor today, if a lemma name in a hint or solution is not found, the tactics <code>exact?</code> and <code>apply?</code> search the library for the current name.</p></div>

**In the workspace.** The Lean workspace opens the template with the statements locked. You see Lean's goal view beside the code.

**You submit.** The `.lean` file.

**Checked by.** It builds against the pinned Mathlib; it has no `sorry`; `#print axioms` for each theorem shows only the three standard axioms; the statements are unchanged. Labs L6 and L7 also have a short written answer, judged against the standard.

**Today.** The [Lean 4 web editor](https://live.lean-lang.org/), which loads Mathlib in the browser. Check the same four things yourself.

### L1 The Natural Number Game (week 1)

Play the Tutorial and Addition worlds of the [Natural Number Game](https://adam.math.hhu.de), which builds the natural numbers from zero and successor and proves facts like `$a+b=b+a$` by induction. In the workspace the game runs inside the site and your progress is recorded; today the game saves progress in your browser. Done when both worlds are complete. Extend: write on paper the proof of `add_comm` that the game led you to, as you would in a note.

### L2 The limit of a sum (week 5)

State the definition of a limit of a sequence yourself and prove the sum law from it.

```lean
import Mathlib

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, |a n - L| < ε

theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ}
    (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n ↦ a n + b n) (A + B) := by
  sorry
```

Hints: `intro ε hε`, then use `ha (ε / 2)` and `hb (ε / 2)`; take `max N₁ N₂`; `abs_lt` turns an absolute value into two inequalities, and `linarith` finishes. Extend: prove that a constant sequence tends to its value.

<details class="qz"><summary>Worked solution</summary><pre><code>theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ}
    (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n ↦ a n + b n) (A + B) := by
  intro ε hε
  obtain ⟨N₁, hN₁⟩ := ha (ε / 2) (by linarith)
  obtain ⟨N₂, hN₂⟩ := hb (ε / 2) (by linarith)
  refine ⟨max N₁ N₂, fun n hn =&gt; ?_⟩
  have h1 := hN₁ n (le_trans (le_max_left _ _) hn)
  have h2 := hN₂ n (le_trans (le_max_right _ _) hn)
  show |a n + b n - (A + B)| &lt; ε
  rw [abs_lt] at h1 h2 ⊢
  constructor &lt;;&gt; linarith [h1.1, h1.2, h2.1, h2.2]</code></pre><p>The proof is the paper proof line by line: split `$\varepsilon$` in half, wait until both sequences are close, then add the two inequalities. For the Extend, given `$\varepsilon$` take `$N=0$`; then `$\lvert c-c\rvert=0<\varepsilon$`, which <code>simpa using hε</code> closes.</p></details>

### L3 Derivatives in Mathlib (week 12)

Mathlib writes "`$f$` has derivative `$f'$` at `$x$`" as `HasDerivAt f f' x`. Prove a derivative by combining library facts, the way the rules of week 8 combine.

```lean
import Mathlib

example (x : ℝ) : HasDerivAt (fun x ↦ x ^ 2 + 3 * x) (2 * x + 3) x := by
  sorry
```

Hints: `hasDerivAt_pow`, `hasDerivAt_id`, `HasDerivAt.const_mul` and `HasDerivAt.add`; `convert … using 1` leaves the arithmetic for `simp` and `ring`. Extend: prove the same fact for `fun x ↦ Real.sin x * x` using `HasDerivAt.mul`.

<details class="qz"><summary>Worked solution</summary><pre><code>example (x : ℝ) : HasDerivAt (fun x ↦ x ^ 2 + 3 * x) (2 * x + 3) x := by
  have h1 := hasDerivAt_pow 2 x
  have h2 := (hasDerivAt_id x).const_mul (3 : ℝ)
  convert h1.add h2 using 1
  · ext y; simp
  · simp; ring</code></pre><p><code>h1</code> says `$x^2$` has derivative `$2x^{2-1}$`, <code>h2</code> that `$3x$` has derivative `$3\cdot 1$`, and the sum rule adds them. The two goals left by <code>convert</code> say the functions and the derivatives agree after simplification.</p></details>

### L4 The fundamental theorem in Mathlib (week 19)

Mathlib's version of the second half of the fundamental theorem is `intervalIntegral.integral_eq_sub_of_hasDerivAt`: if `f` has derivative `f' x` at every `x` between `a` and `b`, and `f'` is integrable there, then `∫ y in a..b, f' y = f b - f a`. Use it to compute an integral.

```lean
import Mathlib

example : ∫ x in (0 : ℝ)..1, 2 * x = 1 := by
  sorry
```

Hints: first prove `∀ x ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt (fun x ↦ x ^ 2) (2 * x) x`; integrability of a continuous function comes from `Continuous.intervalIntegrable`; `norm_num` finishes. Extend: compare the hypotheses of the Mathlib theorem with your week 15 statement. Which one is weaker, and does V7's Cantor function satisfy it?

<details class="qz"><summary>Worked solution</summary><pre><code>example : ∫ x in (0 : ℝ)..1, 2 * x = 1 := by
  have hd : ∀ x ∈ Set.uIcc (0 : ℝ) 1, HasDerivAt (fun x ↦ x ^ 2) (2 * x) x := by
    intro x _
    simpa using hasDerivAt_pow 2 x
  have hi : IntervalIntegrable (fun x : ℝ ↦ 2 * x) MeasureTheory.volume 0 1 :=
    (continuous_const.mul continuous_id).intervalIntegrable 0 1
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hd hi]
  norm_num</code></pre><p>The theorem asks for a derivative at every point of the closed interval and an integrable derivative, exactly the hypotheses of week 15. The Cantor function fails the first: it has no derivative on the Cantor set.</p></details>

### L5 Geometric series (week 25)

Prove the finite geometric sum by induction, then use Mathlib's infinite version.

```lean
import Mathlib

open Finset in
theorem geom_sum (r : ℝ) (n : ℕ) :
    (1 - r) * ∑ i ∈ range n, r ^ i = 1 - r ^ n := by
  sorry

example : ∑' n : ℕ, (1 / 2 : ℝ) ^ n = 2 := by
  sorry
```

Hints: `induction n with`, then `Finset.sum_range_succ` and `ring`; for the second, `tsum_geometric_of_lt_one`. Extend: state, without proving, that the series `$\sum 1/n$` diverges, using Mathlib's `Summable`.

<details class="qz"><summary>Worked solution</summary><pre><code>open Finset in
theorem geom_sum (r : ℝ) (n : ℕ) :
    (1 - r) * ∑ i ∈ range n, r ^ i = 1 - r ^ n := by
  induction n with
  | zero =&gt; simp
  | succ n ih =&gt; rw [sum_range_succ, mul_add, ih]; ring
example : ∑' n : ℕ, (1 / 2 : ℝ) ^ n = 2 := by
  rw [tsum_geometric_of_lt_one (by norm_num) (by norm_num)]
  norm_num</code></pre><p>Extend: <code>¬ Summable (fun n : ℕ ↦ 1 / (n : ℝ))</code>. Mathlib proves it as <code>Real.not_summable_one_div_natCast</code>, if the name has not moved.</p></details>

### L6 Reading the inverse function theorem (week 31)

Find the inverse function theorem in Mathlib (it lives under `Mathlib/Analysis/Calculus/InverseFunctionTheorem/`). With `#check`, print the main statement. In a half-page answer, translate it into the language of week 31: what is `HasStrictFDerivAt`, why is a continuous linear equivalence the right hypothesis, and what does the conclusion give you? Judged against the standard; the `#check` lines must build.

### L7 Reading Mathlib like a researcher (week 36)

Choose one theorem from the course and trace it in Mathlib: its statement, the definitions it uses, and one lemma its proof depends on. Write a one-page note in the project format that a classmate could follow. Judged against the standard; any Lean you include must build.

### L8 Formalize one result from the course (week 38)

Choose a result from the course that is not already in Mathlib in the same form, state it in Lean, and prove it, using Mathlib for everything else. Agree the statement with a grader first; in the workspace this is a form you submit before you start. Done when the file passes all four automatic checks and the grader accepts that the statement says what the theorem says.

## Capstone · an explainer (week 39)

Make a 5 to 10 minute explainer of one theorem from the course, aimed at a classmate who has not yet met it. Submit the video, its figure (made to the Project A standard), a one-page note with the full proof, and a Lean statement of the theorem (honors track: with a proof). In the workspace you upload or record the video on the project page; reviewers watch it there with the note beside it and score it on the five-point standard plus one more: would a classmate understand the theorem after watching it once? Today, record with any screen recorder and share the files with your grader.
