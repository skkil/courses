import type { Course } from "../types";

const course: Course = {
  slug: "calculus",
  code: "MATH 110",
  title: "Calculus",
  en: "Calculus: From the Real Numbers to the Doorway of Analysis",
  tagline:
    "Single-variable, series and multivariable calculus taught picture first, then definition, then proof, ending where real analysis, manifolds and formal proof begin.",
  description:
    "A pure mathematics course. It starts from high-school algebra and trigonometry, builds the real numbers and limits carefully, and develops the derivative, the integral, series and Fourier series, a first look at differential equations, and multivariable and vector calculus up to the theorems of Green, Stokes and Gauss. Every big idea is met first as a picture you can move, then given a precise definition, then proved. Thirteen short visual projects turn the most striking ideas into professional figures with a one-page mathematical note each, and eight Lean labs give a first taste of how research mathematicians state and check theorems by machine. The last part shows where calculus leads and names questions that are still open.",
  level: "Starts from high-school algebra and trigonometry; ends at the doorway to real analysis and differential geometry",
  language: "English",
  status: "active",
  prerequisites: [
    "High-school algebra: manipulating expressions, solving equations and inequalities, functions and their graphs",
    "Trigonometry: the unit circle, sine and cosine, the standard identities",
    "No calculus, proof writing or programming is assumed. Week 0 teaches how to read and write a proof.",
    "A browser. The course's visuals run in Desmos, GeoGebra and the course's own explorers; nothing needs installing.",
  ],
  outcomes: [
    "Prove the basic theorems of single-variable calculus from the completeness of the real numbers: the intermediate and extreme value theorems, the mean value theorem, the fundamental theorem of calculus and Taylor's theorem.",
    "Compute derivatives, integrals, series and multivariable integrals fluently, and know exactly which hypotheses each technique needs.",
    "Explain with counterexamples why the definitions are stated as they are: Thomae's function, the Weierstrass function, the Cantor function, conditionally convergent series.",
    "Use power series and Fourier series, and explain their convergence, including the Gibbs phenomenon and the role of complex singularities.",
    "Work with the derivative of a map between spaces of several dimensions as a linear map, use the inverse and implicit function theorems, and apply Lagrange multipliers.",
    "State and use the theorems of Green, Stokes and Gauss, and see them as one theorem about differential forms.",
    "Make a publication-quality mathematical figure and a one-page note that states a theorem precisely and proves it.",
    "State small theorems in Lean 4, find results in Mathlib, and prove simple facts about limits, derivatives and integrals by machine.",
  ],
  parts: [
    { key: "P0", title: "Orientation", en: "Orientation", blurb: "What calculus is for, how to read and write a proof, and how the course works." },
    { key: "P1", title: "Real Numbers, Functions and Limits", en: "Real Numbers, Functions and Limits", blurb: "Completeness, functions, limits with epsilon and delta, continuity, and sequences." },
    { key: "P2", title: "The Derivative", en: "The Derivative", blurb: "The best linear approximation, the rules, the elementary functions, the mean value theorem, convexity and Newton's method." },
    { key: "P3", title: "The Integral", en: "The Integral", blurb: "Riemann and Darboux sums, integrability, the fundamental theorem, techniques, applications and improper integrals." },
    { key: "P4", title: "Series and Approximation", en: "Series and Approximation", blurb: "Convergence tests, power series, Taylor's theorem, uniform convergence and Fourier series." },
    { key: "P5", title: "Differential Equations, a First Look", en: "Differential Equations, a First Look", blurb: "Slope fields, separable and linear equations, existence and uniqueness, the pendulum." },
    { key: "P6", title: "Multivariable and Vector Calculus", en: "Multivariable and Vector Calculus", blurb: "The derivative as a linear map, optimization, the inverse and implicit function theorems, multiple integrals and the theorems of Green, Stokes and Gauss." },
    { key: "P7", title: "Toward Research", en: "Toward Research", blurb: "Where calculus leads, open questions, and the capstone explainer." },
  ],
  projects: [
    {
      key: "A",
      name: "Project A · Visual projects",
      en: "Project A · Thirteen visual projects",
      blurb:
        "Thirteen short projects, each one sitting of two to four hours, built around one striking picture: Newton's method in the complex plane, Gabriel's horn, the devil's staircase, Fourier epicycles, the volume of the n-ball. Each ends with a professional figure and a one-page note that states a theorem and proves it. No code.",
      milestones: [
        { week: 0, text: "V1 Zoom to linearity" },
        { week: 3, text: "V2 The epsilon-delta game" },
        { week: 6, text: "V3 Smooth, kinked and nowhere smooth" },
        { week: 11, text: "V4 Newton's method in the complex plane" },
        { week: 14, text: "V5 Watching the area accumulate" },
        { week: 17, text: "V6 Gabriel's horn" },
        { week: 19, text: "V7 The devil's staircase" },
        { week: 20, text: "V8 Rearranging a series to hit any target" },
        { week: 22, text: "V9 Why Taylor series stop working" },
        { week: 24, text: "V10 Drawing with circles" },
        { week: 26, text: "V11 Slope fields and the pendulum" },
        { week: 29, text: "V12 Contour maps, gradients and Lagrange" },
        { week: 32, text: "V13 The Jacobian stretches area, and the n-ball" },
      ],
    },
    {
      key: "B",
      name: "Project B · Lean labs",
      en: "Project B · Eight Lean labs",
      blurb:
        "Eight short labs in Lean 4 with Mathlib, the language and library research mathematicians use to check proofs by machine. They go from the Natural Number Game to proving a limit law, using the fundamental theorem of calculus from the library, and reading Mathlib the way a researcher does. Optional in the main track, required in the honors track.",
      milestones: [
        { week: 1, text: "L1 The Natural Number Game" },
        { week: 5, text: "L2 The limit of a sum" },
        { week: 12, text: "L3 Derivatives in Mathlib" },
        { week: 19, text: "L4 The fundamental theorem in Mathlib" },
        { week: 25, text: "L5 Geometric series" },
        { week: 31, text: "L6 Reading the inverse function theorem" },
        { week: 36, text: "L7 Reading Mathlib like a researcher" },
        { week: 38, text: "L8 Formalize one result from the course" },
      ],
    },
    {
      key: "R",
      name: "Research track",
      en: "Research Track",
      blurb:
        "Each week leaves questions to think about, collected on the Research notes tab. The track ends with a survey of where calculus leads, a list of open questions anyone can state, and a capstone: a 5 to 10 minute explainer of one theorem, with a note and a Lean statement.",
      milestones: [
        { week: 0, text: "Start a notebook of questions" },
        { week: 19, text: "Where the fundamental theorem fails: write up one counterexample" },
        { week: 38, text: "Where calculus leads, and open questions" },
        { week: 39, text: "Capstone explainer" },
      ],
    },
  ],
  resources: [
    { title: "Gilbert Strang, Calculus (MIT OpenCourseWare)", href: "https://ocw.mit.edu/courses/res-18-001-calculus-fall-2023/", kind: "book", note: "A complete free textbook with an applied, intuitive voice. The main free reading for computation and examples." },
    { title: "OpenStax, Calculus Volume 1", href: "https://openstax.org/books/calculus-volume-1/pages/index", kind: "book", note: "Free and clearly laid out, with many exercises. Volumes 2 and 3 cover series and multivariable calculus." },
    { title: "Richard Hammack, Book of Proof", href: "https://www.people.vcu.edu/~rhammack/BookOfProof", kind: "book", note: "Free. How to read and write proofs; used in week 0 and whenever a proof technique first appears." },
    { title: "MIT 18.01SC Single Variable Calculus", href: "https://www.ocw.mit.edu/courses/18-01sc-single-variable-calculus-fall-2010/pages/syllabus", kind: "course", note: "Full lectures, recitations and problem sets for Parts 1 to 4." },
    { title: "MIT 18.02SC Multivariable Calculus", href: "https://www.ocw.mit.edu/courses/18-02sc-multivariable-calculus-fall-2010/pages/syllabus", kind: "course", note: "Full lectures and problem sets for Part 6." },
    { title: "MIT 18.100A Real Analysis", href: "https://ocw.mit.edu/courses/18-100a-real-analysis-fall-2020", kind: "course", note: "The natural next course; its first half overlaps the starred proofs here." },
    { title: "3Blue1Brown, Essence of Calculus", href: "https://3blue1brown.com/lessons/essence-of-calculus", kind: "video", note: "Short animated lessons on the core ideas; the model for this course's picture-first style." },
    { title: "Mathematics in Lean (Avigad and Massot)", href: "https://www.imo.universite-paris-saclay.fr/~patrick.massot/mil/index.html", kind: "book", note: "The standard introduction to doing mathematics in Lean 4 with Mathlib; used in the Lean labs." },
    { title: "Terence Tao, Analysis I: a Lean companion", href: "https://teorth.github.io/analysis/sec72", kind: "book", note: "Tao's own Lean formalization of his analysis text, section by section. Read alongside Parts 1, 3 and 4 if you take the honors track." },
    { title: "Lean community and Mathlib", href: "https://leanprover-community.github.io", kind: "docs", note: "Installation, documentation and the library of formalized mathematics." },
    { title: "Lean 4 web editor", href: "https://live.lean-lang.org/", kind: "tool", note: "Lean with Mathlib in the browser. Enough for every Lean lab." },
    { title: "Desmos", href: "https://desmos.com/about", kind: "tool", note: "Free graphing calculator with sliders and animation; the main 2D tool for the visual projects." },
    { title: "GeoGebra", href: "https://geogebra.org/download", kind: "tool", note: "Free 3D graphing and geometry, with a computer algebra view; used for surfaces, solids and vector fields." },
    { title: "Typst", href: "https://typst.app", kind: "tool", note: "A modern typesetting system with a free web editor; LaTeX works equally well for the project notes." },
  ],
  scripts: ["explorers.js"],
  extraPages: [
    { slug: "projects", label: "Projects" },
    { slug: "research", label: "Research" },
    { slug: "notes", label: "Research notes" },
  ],
};

export default course;
