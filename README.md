# skkil courses

Graduate-depth courses you learn by building. Site: https://skkil.github.io/courses/

Each course is a sequence of weekly lectures with labs, open research problems, problem sets and annotated reading lists, organised around long-running projects.

## Layout

```text
src/
  courses/
    index.ts                   the course list: one entry per course puts it on the hub page
    types.ts                   the shape of a course's data
    <slug>/course.ts           one course: parts, projects, outcomes, resources
  content/
    lectures/<slug>/           one Markdown file per week: w00.md, w01.md, ...
    units/<slug>/wNN/          optional: a week split into video-sized lessons, lab problems and exercises
    pages/<slug>/              the course's extra tabs (projects, research, notes, ...)
  pages/                       routes: hub, course overview, syllabus, lectures and pages
  layouts/, styles/, lib/      shared layouts, styles and helpers (lib/math.mjs: math rendering for courses that opt in)
public/
  site.js                      shared script for every course: progress, research notes, copy buttons, hardware form
  <slug>/                      a course's own scripts, if any (for example public/ml-systems/data.js and widgets.js)
```

The shared layout, hub page, styles, `site.js` and this README are shared by all courses. Change them only on purpose, and keep this README accurate when you do.

## Adding a course

1. Create `src/courses/<slug>/course.ts` (copy an existing one for the shape; `src/courses/types.ts` documents each field).
2. Import it in `src/courses/index.ts` and add it to the `courses` array. That one line is the only change to shared files a new course needs.
3. Write `src/content/lectures/<slug>/w00.md` onwards. Weeks not yet written stay as files with `status: "planned"`; the syllabus shows them as "In preparation" with their outline.
4. Optionally add tab pages in `src/content/pages/<slug>/` and course scripts in `public/<slug>/` (list them in `scripts` in course.ts).
5. Run `npm run build` locally, then `git pull --rebase` before you push, because several courses are developed in parallel.

## Lecture file format

Frontmatter: `course`, `week`, `part` (a key from the course's `parts`), `title`, `summary`, `status` (`ready` | `draft` | `planned`), `topics`, `projects` (keys from the course's `projects`), `lab`, `gap` (the week's headline open problem).

The body is Markdown. Boxes such as labs, open problems and quizzes are raw HTML. Do not leave blank lines inside an HTML block, because Markdown ends the block at a blank line; inside `<pre>`, write a blank line as `<!---->`. Escape `<`, `>` and `&` inside `<pre>` and `<code>`.

Common blocks:

- `<div class="lab">…</div>` a lab, `<div class="gap" data-gap="wNN-k">…</div>` an open problem with a notes box saved in the browser and collected on the Research notes tab (needs `extraPages` with a `notes` page),
- `<div class="lens">…</div>` an engineer's view aside, `<div class="callout">…</div>` a callout,
- `<div class="qz">…</div>` a quiz, `<ul class="reads">…</ul>` an annotated reading list,
- `<details>` for worked solutions.

## Weeks split into video-sized units

A week can be split into short units, each one page and one video: lessons (`lNN-<slug>.md`, 5 to 10 minutes, one idea each), lab problems (`labNN-<slug>.md`, one hands-on problem with steps and a worked solution) and exercises (`exNN-<slug>.md`, one pen-and-paper problem with hints and a worked solution). Put them in `src/content/units/<slug>/wNN/`. Each is served at `/<slug>/wNN/<file>/`, and the week page (`wNN.md`) then shows the list of units at the top and keeps the overview: objectives, prerequisites, how to take the week, open problems, quiz and reading list.

Unit frontmatter: `course`, `week`, `kind` (`lesson` | `lab` | `exercise`), `order` (1, 2, ... within its kind), `title`, `minutes`, `summary`, and optionally `covers` (what the unit teaches), `needs` (for labs: hardware, files, time), `chapters` (the video outline, `- { t: "1:30", title: "..." }`, also usable as YouTube chapters), `recap` (sentences shown in a Recap box) and `video` (a YouTube video id; the page embeds it, and shows a "Video in production" note until it is set).

In a lab or exercise, a `## Worked solution` section is folded behind a "Show the worked solution" button. Extra blocks for units: `<div class="keyidea">`, `<div class="expect">` (what you should see after a step), `<div class="pitfall">`. Links from a unit page are one level deeper: other weeks are `../../wNN/`, tabs `../../hardware/`, sibling units `../l02-<slug>/`, the week page `../`.

## Mathematics in a course

A course can opt in to typeset mathematics, rendered with KaTeX at build time so pages need no math script. Today only `calculus` does. To opt in another course, add its slug to `MATH_COURSES` in `src/lib/math.mjs` and copy `public/calculus/katex/` and `public/calculus/math.css` into `public/<slug>/` (or point `CSS_HREFS` at a shared copy). The helper runs as a Sätteri plugin (`markdown.processor` in `astro.config.mjs`) and touches only Markdown files under that course's `lectures`, `pages` and `units` folders, so `$` in other courses stays plain text.

In an opted-in course:

- inline math is an inline code span that starts and ends with `$`, written as a dollar sign, the TeX and a dollar sign between backticks;
- display math is a fenced code block whose language is `math`;
- inside raw HTML boxes (labs, `<details>`, tables), write `<code>$x^2$</code>`, escaping `<`, `>` and `&` in the TeX as `&lt;`, `&gt;` and `&amp;`. This form works only inside an HTML block; in an ordinary Markdown paragraph use the backtick form.

A TeX error fails the build and names the file, so a typo never reaches the site. Avoid `|` inside math in Markdown tables; use `\lvert` and `\rvert`.

## Running locally

```bash
npm ci
npm run dev      # http://localhost:4321/courses/
npm run build    # output in dist/
```

Pushing to `main` builds the site with GitHub Actions and deploys it to GitHub Pages (Settings → Pages → Source: GitHub Actions).

