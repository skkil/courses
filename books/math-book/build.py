#!/usr/bin/env python3
"""Build one book from the volumes M1, M2, ... : python3 build.py
It reads the chapters and answers of every ../mNN-<title>/ and changes nothing there. The prefaces and covers of the
volumes stay out, and front.tex takes their place. A pointer such as "Volume M5, Chapter 2" becomes a link."""
import re, subprocess, shutil, sys
from pathlib import Path
here = Path(__file__).resolve().parent
src = here / "build" / "src"
vols = sorted(p for p in here.parent.glob("m[0-9][0-9]-*") if (p / "main.tex").exists())
ids = {f"M{int(v.name[1:3])}" for v in vols}
SKIP = re.compile(r"\\(chapter|section|subsection|lab|addcontentsline|markboth|problemgroup|answersfor|answerhead)\b\*?\s*[\[{]")
PTR = re.compile(r"(?P<a>(?:Volume~)?(?P<v>M\d+), (?P<k>Chapter|Section)~(?P<n>\d+(?:\.\d+)?))(?![\d.]*\d)"
                 r"|(?P<b>(?P<k2>Chapter|Section)~(?P<n2>\d+(?:\.\d+)?) of Volume~(?P<v2>M\d+))"
                 r"|(?P<c>Volume~(?P<v3>M\d+))"
                 r"|(?P<d>(?P<k4>Chapter|Section)~(?P<n4>\d+(?:\.\d+)?))(?![\d.]*\d)")
wanted = set()

def linked(text, own):
    def one(m):
        if m["a"]: t, v, k, n = m["a"], m["v"], m["k"], m["n"]
        elif m["b"]: t, v, k, n = m["b"], m["v2"], m["k2"], m["n2"]
        elif m["c"]: t, v, k, n = m["c"], m["v3"], None, None
        else: t, v, k, n = m["d"], own, m["k4"], m["n4"]
        if v not in ids: return t                       # a volume that isn't written yet
        if k and ("." in n) != (k == "Section"): return t
        dest = f"volume.{v}" if k is None else (f"chapter.{v}.{n}" if k == "Chapter" else f"section.at.{v}.{n}")
        wanted.add((dest, own, t))
        return rf"\mblink{{{dest}}}{{{t}}}"
    out, code = [], False
    for line in text.split("\n"):
        if re.search(r"\\begin\{code\}", line): code = True
        out.append(line if code or SKIP.search(line) or line.lstrip().startswith("%") else PTR.sub(one, line))
        if re.search(r"\\end\{code\}", line): code = False
    return "\n".join(out)

body = []
for v in vols:
    vid = f"M{int(v.name[1:3])}"
    main = (v / "main.tex").read_text()
    title = re.search(r"\\corecover(?:\[\w+\])?\{M\d+\}\{(.*?)\}\{", main)[1]
    front, back = main.split(r"\backmatter")
    for d in ("chapters", "answers"):
        (src / v.name / d).mkdir(parents=True, exist_ok=True)
        for f in (v / d).glob("*.tex"):
            (src / v.name / d / f.name).write_text(linked(f.read_text(), vid))
    parts = [p for p in re.findall(r"\\include\{(.*?)\}", front) if p != "chapters/preface"]
    answers = re.findall(r"\\input\{(.*?)\}", back)
    s = f"build/src/{v.name}"
    body.append("\\begingroup\\makeatletter\\def\\input@path{{%s/}{../%s/}}\\makeatother\\graphicspath{{../%s/}}" % (s, v.name, v.name))
    body.append(rf"\volume{{{vid}}}{{{title}}}")
    body += [rf"\clearpage\input{{{s}/{p}}}" for p in parts]
    body.append(r"\volumeanswers")
    body += [rf"\input{{{s}/{p}}}" for p in answers]
    body.append(r"\clearpage\stopcontents[vol]\endgroup")
(here / "build" / "volumes.tex").write_text("\n".join(body) + "\n")
run = subprocess.run(["latexmk", "-xelatex", "-interaction=nonstopmode", "-halt-on-error", "-outdir=build", "main.tex"], cwd=here)
if run.returncode: sys.exit(run.returncode)
shutil.copy(here / "build" / "main.pdf", here / "math-book.pdf")
