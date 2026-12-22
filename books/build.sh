#!/bin/sh
# Build one volume: ./build.sh vol01-numbers-and-first-algebra
set -e
cd "$(dirname "$0")/$1"
mkdir -p build/chapters
latexmk -xelatex -interaction=nonstopmode -halt-on-error -outdir=build main.tex
cp build/main.pdf "$1.pdf"
