# Books

LaTeX source and PDFs for a series of textbooks in mathematics, physics and engineering, written in order from Volume 1. The books are read as PDFs. They are not part of the course site: the site build uses only `src/` and `public/`, and nothing here is copied into it.

```text
books/
  style/mathbook.sty        page style, boxes, problems and answers, shared by every volume
  build.sh                  ./build.sh vol01-numbers-and-first-algebra
  volNN-<title>/
    main.tex                the volume
    chapters/chNN.tex       one file per chapter
    answers/chNN.tex        short answers, and full solutions for the starred problems
    project/                files for the volume's project
    volNN-<title>.pdf       the finished book
```

Building needs XeLaTeX and latexmk (TeX Live with the Latin Modern fonts, TikZ, pgfplots and tcolorbox). The build stops with an error if a chapter doesn't have exactly 25 problems with 5 starred, or if its answers are incomplete.

Commits that touch only this folder carry `[skip ci]`, so that they don't redeploy the site.
