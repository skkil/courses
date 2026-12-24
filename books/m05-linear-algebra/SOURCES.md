# Sources of Volume M5, Linear Algebra

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Problem 10: alloys with 88% copper, 8% tin, 4% zinc (C90300) and 88% copper, 10% tin, 2% zinc (C90500): https://en.wikipedia.org/wiki/Gunmetal . Brass with 70% copper, 30% zinc (cartridge brass): https://saami.org/glossary/cartridge-brass/ . The bronze with 10% tin as the foundry's stock is invented.
- Problem 12: drag, two numbers without units, the first a function of the second (for liquids; in fast gas flows the speed of sound also matters): https://en.wikipedia.org/wiki/Drag_equation
- Balanced equations (propane, octane, pyrite, ammonia, methane): calculated from the formulas. That the ammonia reaction is a step in making nitric acid is textbook knowledge.
- Invented: survey heights, microphones, circuit values, computing time in Problem 6, camera, film ratings, airports, shadow.
- All numbers recomputed with sympy and Octave 8.4 after the merge. The lab was not run in MATLAB.

## Chapter 2
- Problem 11: three kinds of color cells; different spectra that look the same: https://en.wikipedia.org/wiki/Metamerism_(color)
- Problem 15: alpha quartz a = 4.9133, c = 5.4053 angstrom, Z = 3, specific gravity 2.65: https://en.wikipedia.org/wiki/Quartz (the text rounds to 4.913 and 5.405; calculated density 2.65 g/cm3). Mass of one SiO2 unit: 60.084 g/mol divided by 6.02214076e23, calculated.
- det uses LU and is unsafe as a test for singular matrices: https://www.mathworks.com/help/matlab/ref/det.html
- det(magic(4)) = -1.4495e-12, det(magic(6)) = 4.6e-9, ranks of magic(n) for n = 3 to 16, the times of detcof and logdet: runs in Octave 8.4 on our machine. The lab was not run in MATLAB, where the rounded determinants may differ.
- 20! terms at 1e10 per second: 7.7 years, calculated.
- Invented: the machine with 40 sensors and its six signals, roundabout, field corners, triangle, atom positions (corners of a cube).

## Chapter 3
- PageRank: Brin and Page, "The Anatomy of a Large-Scale Hypertextual Web Search Engine", Stanford, 1998: www2.math.upenn.edu/~kazdan/210/LectureNotes/Google/Brin-Page.html (d usually 0.85, principal eigenvector of the link matrix).
- `roots` calculates the eigenvalues of the companion matrix (Problem 24): mathworks.com/help/matlab/ref/roots.html, section Algorithms.
- Bird, machine, medicine, house, bikes, loans, rabbits and foxes, webs: invented models and numbers, called models in the text.
- All numbers of text, lab, problems and answers computed again (sympy, numpy, Octave 8.4). Not run in MATLAB.

## Chapter 4
- Day lengths in Seoul (37.566 N, 126.978 E), 21st of each month of 2026: calculated with the equations of the NOAA solar calculator (zenith 90.833 degrees), rounded to minutes. Calculated again independently for the new chapter: the same 12 whole minutes. Compared with sunrise-sunset.org/kr/seoul for December 2026 and June 21: within 12 seconds.
- Monthly mean temperatures in Seoul (station 47108, Problem 14): Japan Meteorological Agency, data.jma.go.jp/cpd/monitor/nrmlist/NrmMonth.php?stn=47108. The page calls them normals; the period isn't stated there.
- Savitzky-Golay weights -3, 12, 17, 12, -3 over 35: en.wikipedia.org/wiki/Savitzky-Golay_filter (and derived in the text).
- Kaczmarz's method (Problem 25): arxiv.org/pdf/1409.8310.
- Surveying (from Chapter 1), robot, electricity, scales, phone, cells, cyclist, pillar, shelf, ball: invented numbers.
- All numbers computed again (numpy, sympy, Octave 8.4). Not run in MATLAB.

## Chapter 5
- Cholesky takes half the work of LU: https://en.wikipedia.org/wiki/Cholesky_decomposition (n^3/3 against 2n^3/3 operations, multiplications and additions together).
- The photo is calculated by labs/makeface.m. It shows no real person. Shares and errors in the first figure and in the lab were computed from labs/face.png (Octave 8.4).
- Every number, example and answer was recomputed in Octave. Not run in MATLAB.
- Invented: lost boat, weights on springs, leaves, boxes, film stars, steel plate, signposts, pump station, rooms, bearings, villages, carts, robot marks.

## Project
- Ranking with random jumps, d usually 0.85: S. Brin and L. Page, The Anatomy of a Large-Scale Hypertextual Web Search Engine, 1998, https://www.ics.uci.edu/~djp3/classes/2008_01_01_INF141/Materials/brin1998.pdf
- The eye sees less fine detail in color than in brightness, used in video and JPEG: https://en.wikipedia.org/wiki/Chroma_subsampling
- The ten pages of the school are invented. The photo is the calculated one of Chapter 5.
- All numbers recomputed in Octave 8.4 with the files in project/. Not run in MATLAB.
