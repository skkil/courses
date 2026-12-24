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

## The math book: volumes M1, M2, ...

The folders `mNN-<title>/` hold the new math book, which replaces the mathematics in the older `volNN` series. A volume is two or three weeks of work: 4 or 5 chapters (M1 is a single chapter to skim), one for each large topic, each with a lab and 25 problems, and one project. They use `style/corebook.sty` on top of `mathbook.sty` and add two things:

```text
  mNN-<title>/
    labs/                   the lab files, for MATLAB or Octave
    labs/out/               what they print, as shown in the book
    SOURCES.md              outside facts and data, and where they were checked
```

The folder `math-book/` holds all of these volumes as one book, `math-book.pdf`. `python3 build.py` there makes it from the chapters and answers in the `mNN` folders, so change a text there and not in `math-book/`. The combined book leaves out the covers and prefaces and opens each volume with its contents.

## The physics and engineering book: volumes P1, P2, ...

The folders `pNN-<title>/` hold the physics and engineering book, in the same form as the math volumes: 4 or 5 chapters, each with a lab and 25 problems, and one project. They load `style/physbook.sty` after `corebook.sty` (arrows for forces, springs, circuits).

Building needs XeLaTeX and latexmk (TeX Live with the Latin Modern fonts, TikZ, pgfplots and tcolorbox). The build stops with an error if a chapter doesn't have exactly 25 problems with 5 starred, or if its answers are incomplete.

Commits that touch only this folder carry `[skip ci]`, so that they don't redeploy the site.
