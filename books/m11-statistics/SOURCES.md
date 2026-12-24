# Sources of Volume M11, Statistics

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Literary Digest 1936, final returns Landon 1,293,669, Roosevelt 972,897 (together 2,266,566, 57.1 and 42.9 percent of the two): the Digest's own report, https://historymatters.gmu.edu/d/5168 (as read through WebFetch).
- About 10 million ballots sent, nearly 2.4 million replies: S. L. Lohr, J. M. Brick, Roosevelt Predicted to Win: Revisiting the 1936 Literary Digest Poll, Statistics and Public Policy 2017, https://www.gwern.net/doc/statistics/bias/2017-lohr.pdf
- Roosevelt 62.5 percent of the two-party vote against 42.9 in the poll, error 19.6 points = 13.7 (nonresponse) + 5.9 (sample), estimated from the Gallup (AIPO) poll of May 1937; bulk of the addresses from telephone directories and car registers: D. Lusinchi, "President" Landon and the 1936 Literary Digest Poll, Social Science History 36(1), 2012, https://pdixon.stat.iastate.edu/stat587/resources/president-landon-and-the-1936-literary-digest-poll-were-automobile-and-telephone-owners-to-blame.pdf (read through WebFetch)
- Anscombe's quartet (F. J. Anscombe, Graphs in Statistical Analysis, 1973): all 44 pairs taken from https://raw.githubusercontent.com/vincentarelbundock/Rdatasets/master/csv/datasets/anscombe.csv and equal to https://raw.githubusercontent.com/mwaskom/seaborn-data/master/anscombe.csv ; means, standard deviations, r and line recomputed.
- German tanks, June 1941: 244 a month by serial numbers, 1,550 by intelligence, 271 in German records (Ruggles and Brodie 1947): https://en.wikipedia.org/wiki/German_tank_problem and Table 1 of https://arxiv.org/pdf/2301.00046
- These tank figures were read only in secondary sources (Wikipedia cites Ruggles and Brodie 1947, p. 89, for the monthly table). The text says "the figures quoted for June 1941" and no more.
- Simulated: the 40 calls (gamma law with k = 2, mean 5 minutes, rounded; labs/calls.txt). Invented: all numbers in the problems, the graduates, the scales, the pendulum, the losses, the lamps.
- Median of a large sample has variance 1/(4 n f^2): known, pointer to M36.8, checked by simulation.
- All numbers computed exactly (Python, SciPy) and by simulation (Octave 8.4). Not run in MATLAB.
- Octave 8.4: betaincinv gives wrong values, for example betaincinv(0.01, 50, 0.5) = 0.9570 in place of 0.9355. So tquant and fquant use fzero.

## Chapter 2
- The tea experiment, eight cups, four of each kind, in R. A. Fisher, The Design of Experiments (1935), 1 in 70: https://en.wikipedia.org/wiki/Lady_tasting_tea (secondary, the book itself was not read. The text says only that the book describes such a test, not that or how the lady passed it.)
- Invented: the twelve packets, shafts, pumps, batteries, accidents, studies. Figure of 60 intervals: simulated (Python, seed 5).
- Quantiles of t and chi-square from labs/tquant.m and labs/chi2quant.m, compared with SciPy at 1,300 points (labs/README.txt).
- Coverage 0.876 and 0.957 for n = 20, p = 0.1, power of the t test 0.782 (n = 32) and 0.808 (n = 34), all other numbers: exact (SciPy) and simulated (Octave 8.4). Not run in MATLAB.

## Chapter 3
- Student's sleep data, all 20 values, differences and averages: Student (1908), text at https://york.ac.uk/depts/maths/histstat/student.pdf ; compared value by value with R's data set sleep, https://raw.githubusercontent.com/vincentarelbundock/Rdatasets/master/csv/datasets/sleep.csv (equal). Student's s.d. (1.70, 1.90, 1.17) divide by n, ours by n - 1.
- Polio vaccine trial 1954, placebo areas: 200,745 / 33, 201,229 / 115, not inoculated 338,778 / 121 paralytic cases, rates 16, 57, 36; volunteers differ, double-blind: Meier's article, https://webpages.math.luc.edu/~mgb/courses/s203/MeierPolio.htm ; first two rows also https://www.randomservices.org/random/data/Polio.html
- Mendel, 315, 101, 108, 32 of 556: https://cs.brown.edu/people/rblumber/MendelWeb/Mendel.html (section 8); seven single-trait counts: https://arxiv.org/pdf/1104.2975 (Table 1) and https://www-archiv.fdm.uni-hamburg.de/b-online/library/bio201/mendmonoresult.html ; Fisher's 41.6 with 84 degrees of freedom and P = 0.99993: same arXiv paper, Table 5.
- Kidney stones (Charig and others, BMJ 1986): 81/87, 192/263, 234/270, 55/80, below and above 2 cm: https://pmc.ncbi.nlm.nih.gov/articles/PMC9960320/ and https://bottou.org/feuilleton/confounding-simpson ; totals 273 and 289 of 350: https://pmc.ncbi.nlm.nih.gov/articles/1339981/
- Horse kicks, 280 corps-years 144, 91, 32, 11, 2: https://www.york.ac.uk/depts/maths/histstat/bortkiewicz.htm ; 1875 to 1894, 14 corps, 196 deaths: https://randomservices.org/random/data/HorseKicks.html
- Digits of pi: counted with mpmath.
- Limit 1.36/sqrt(n) of the largest gap: standard asymptotic value (Kolmogorov law), general knowledge; simulated for n = 50.
- Everything else is invented: ropes, reminders, towns, machines, hospitals, cars, reaction times, shop, lung study, spam filters, sensor, drug with dropouts, training, seedlings.
- All numbers computed with SciPy and Octave 8.4. Not run in MATLAB.
- Fresh reader, December 24, 2026: the 5 percent limit of the largest gap (two-sided). Limit law: 0.95-quantile 1.3581, https://math.mit.edu/~rmd/465/edf-ks.pdf . Exact share of samples with D_n > 1.36/sqrt(n) (SciPy kstwo, and simulated): 3.9 percent for n = 20, 4.3 for n = 50, 4.6 for 200, 4.8 for 1,000, 4.9 for 10,000. Problem 17: 0.151 from 400,000 samples.

## Chapter 4
- Student's sleep differences: as in M11-ch03.md.
- Efficiency 3/pi of the rank-sum test for normal data, posterior normality: stated from general knowledge, with pointers to M36.8 and M47.1. No page read.
- Names used without dates: Wilcoxon, Mann-Whitney, Jeffreys, Metropolis, Bayes' table, Lindley's paradox (index only).
- Invented: deliveries, test users, crossing, two scales, rents, loading times, trips, course, machine, drug trials, bakery, faults, lamps.
- All numbers computed exactly (SciPy) or by simulation (Python and Octave 8.4): coverage 88 and 94 percent from 4,000 samples of 15 exponential values with 1,000 resamples each. Not run in MATLAB.
- Fresh reader, December 24, 2026: rank-sum against t for normal data. Table with 0.96 for normal, 1.5 for double exponential, infinite for Cauchy data: https://www.math.ttu.edu/~atrindad/stat5372/Lecture12.pdf . Pitman's formula 12 sigma^2 (int f^2)^2 gives 3/pi = 0.9549 (integrated numerically). Simulated power: t test with 300 per group 0.797, rank sum with 314 per group 0.799, with 300 per group 0.779.
- Posterior normality: the center is the maximum likelihood estimate, https://en.wikipedia.org/wiki/Bernstein%E2%80%93von_Mises_theorem . Checked for a coin with p = 0.3 and a flat prior: total variation distance to the normal law around the MLE 0.080, 0.024, 0.0075, 0.0023 for n = 10, 100, 1,000, 10,000; around the true value it stays near 0.3. The text said "around the true value" and was corrected.
- Coverage 88 and 94 percent repeated (6,000 samples, 2,000 resamples): 88.9 and 94.2, SE 0.4. Problem 19: 24.6 and 5.6 percent (4,000 data sets).

## Project
- Data: NOAA, GHCN-Daily, stations USC00301752 (Cooperstown, NY) and USC00304174 (Ithaca Cornell Univ., NY), read from NOAA's open data bucket https://noaa-ghcn-pds.s3.amazonaws.com/csv/by_station/ (www.ncei.noaa.gov is refused by this session's network). Extract project/summernights.csv: rows with TMIN, June to August, 1961 to 2020, lines unchanged.
- Format, units (tenths of a degree C), quality flags, citation: https://noaa-ghcn-pds.s3.amazonaws.com/readme.txt ; coordinates: ghcnd-stations.txt there. OBS_TIME as hour of observation: column of the by_station files.
- License CC0 1.0, attribution requested: https://raw.githubusercontent.com/awslabs/open-data-registry/main/datasets/noaa-ghcn.yaml
- Weather services compare neighboring stations to find jumps; changes of observation time and instrument shift minimum temperatures: Menne, Williams, Vose (2009), https://www.ncei.noaa.gov/pub/data/ushcn/v2/monthly/menne-etal2009.pdf
- Distance 128 km computed from the coordinates. The cause of the jump in 2009 isn't known to us; text says so.
- Fresh reader, December 24, 2026: all results found again from summernights.csv with an independent Python script. Share of relabelings as extreme as 1.47: about 1.1e-6 (20 million drawn). Correlation of neighboring summers at Cooperstown 0.23 (1961 to 1990) and 0.46 (1991 to 2020), at Ithaca 0.28 and 0.00. Hour of reading at Ithaca 8 until 1998, 7 from 1999.
