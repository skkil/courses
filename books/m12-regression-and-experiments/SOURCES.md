# Sources of Volume M12, Regression and Experiments

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Cherry trees (31 trees: diameter in inches, called Girth in R, height ft, volume cubic ft): R source file trees.R and trees.Rd, https://raw.githubusercontent.com/wch/r-source/trunk/src/library/datasets/data/trees.R ; compared value by value with https://raw.githubusercontent.com/vincentarelbundock/Rdatasets/master/csv/datasets/trees.csv (equal). R cites Meyer 1953 and Ryan, Joiner, Ryan 1976. We convert to cm, m, liters.
- Anscombe's four sets: R source anscombe.R against Rdatasets and https://raw.githubusercontent.com/mwaskom/seaborn-data/master/anscombe.csv (equal). vega-datasets has 4.81 in place of 4.82 (set 1, x = 7); 4.82 is confirmed by https://www.math.uwaterloo.ca/~wcherry/teaching/stat231/fi16.5.pdf . Year 1973, American Statistician 27: https://mathworld.wolfram.com/AnscombesQuartet.html
- Whiteside's house (56 weeks, 1960s, 26 before and 30 after insulation, 1000 cubic feet): Rdatasets MASS/whiteside, csv and doc page (one source only). The doc says that the temperatures are too low for weekly averages and may be averages of daily lows; said in Section 1.5, answer 11 and the head of whiteside.txt. Compared again by the fresh reader (values equal); the text claims only the recorded difference, not an effect of the insulation.
- Stopping distances, 50 cars, 1920s: R source cars.R and cars.Rd (Ezekiel 1930).
- Huber's constant 1.345, Box-Cox family, HC3 form of the robust errors: standard, general knowledge.
- Invented: spring, cables, rents, flats, liquid, absorbances, g by four students, junctions, water use, salt, posters and radio, sensor.
- All numbers computed with NumPy/SciPy and Octave 8.4 (lm against a second program). Not run in MATLAB.

## Chapter 2
- Peas, 24 plots, blocks and N, P, K, pounds per 1/70 acre: R data set npk, https://raw.githubusercontent.com/wch/r-source/trunk/src/library/datasets/man/npk.Rd ; values from Rdatasets csv/datasets/npk.csv and csv/MASS/npk.csv (equal; both copies come from Venables and Ripley, who cite an Imperial College exercise sheet). The original field report wasn't found, so the text names no place or year. The order of plots inside a block is that of the file, not of the field (said in the caption).
- Looms (warpbreaks), 54 values: R source warpbreaks.R against Rdatasets (equal); Tippett 1950, p. 106, as cited in R.
- Studentized range: q(0.95; 3, 6) = 4.339, q(5, 25) = 4.153, q(6, 24) = 4.373 from SciPy, simulated by tukeyq.
- Seven factors in eight runs with D=AB, E=AC, F=BC, G=ABC: checked with design2.
- Invented: ovens, tires, doses, glues, drivers and fuels, villages, shops, firms, households, batches, screening, pupils.
- All numbers computed with NumPy/SciPy and Octave 8.4. Not run in MATLAB.

## Chapter 3
- Seals, 23 flights, temperature of the joint and damage yes or no (7 yes: 53, 57, 58, 63, 70, 70, 75 F). Compared value by value in three lists, equal: R data sets orings of DAAG (names the Presidential Commission's report, vol. 1, pp. 129-131, as source), https://raw.githubusercontent.com/vincentarelbundock/Rdatasets/master/csv/DAAG/orings.csv , and of openintro, .../csv/openintro/orings.csv ; and the table by flight from Dalal, Fowlkes, Hoadley, J. Amer. Statist. Assoc. 84 (1989) 945-957, https://math.montana.edu/shancock/data/Challenger_Data.html (there also 31 F for the launch). The lists differ in the NUMBER of damaged seals at 53 F (2, 3 or 5, by what is counted); we use only yes or no.
- Evening of January 27, 1986, engineers against a launch below 53 F, the coldest joint before: https://www.nasa.gov/history/rogersrep/v1ch5.htm ; forecast there about 26 F at launch time. 31 F is the value of the statistical literature (air at launch 36 F, coldest joint measured about 28 F: https://www.cbsnews.com/network/news/space/home/memorial/51l.html , which also has the failed joint seal and seven dead).
- Two pictures in the commission's report, damaged flights only and all flights: captions of Figures 6 and 7, https://www.nasa.gov/history/rogersrep/v1p146.htm . The quoted sentence in Problem 20 is ours, not a historical one.
- British doctors, coronary deaths and person-years by age and smoking: R data set breslow (boot), .../csv/boot/breslow.csv and .../doc/boot/breslow.html (Doll and Hill; Breslow 1985). ONE source, all ten rows read; no second list could be opened. The help page says 1961 for the questionnaire; 1951 from https://en.wikipedia.org/wiki/British_Doctors_Study .
- Everything else is invented or simulated: bearings, polynomials, machine, roads, driving test, falls, coins, beetles, help line, customers, proteins.
- All numbers computed with Octave 8.4 and NumPy/SciPy. Not run in MATLAB. Fit 15.0429 - 0.2322 T and deviances 28.267, 20.315 agree with deep/M12.txt.
- Added by the fresh reader, December 24, 2026: SECOND SOURCE for the British doctors: https://stat.ethz.ch/education/semesters/FS_2008/regression/RscriptGeneralizedLinearModels.R (course script of ETH Zurich, names no source of its own). All 20 numbers equal ours; it also says "In 1951, all british doctors were sent a questionnaire" and coronary deaths "10 years after this survey".
- 24 flights before Challenger's last one, STS-4 "Unknown: hardware lost at sea", so 23 with recovered rockets: Rogers report, vol. 1, ch. 6, Figure 2, https://www.nasa.gov/history/rogersrep/v1ch6.htm

## Chapter 4
- Snow 1854, first seven weeks: 1,263 deaths in 40,046 houses (Southwark and Vauxhall), 98 in 26,107 (Lambeth), 315 and 37 per 10,000; "no difference in the houses or the people", rich and poor, large and small: https://www.cs.cornell.edu/courses/cs1380/2018sp/textbook/chapters/02/2/snow-s-grand-experiment.html ; rates 315 and 37, pipes in the same streets, Lambeth's move up the river in 1852, similar death rates in 1849 when both had the same water: https://epi-snow.ph.ucla.edu/Stream3_GrandExperiment_d.html . 98/26,107 is 37.5; Snow printed 37.
- Cornfield and others, J. Nat. Cancer Inst. 22 (1959) 173-203, ninefold risk needs a trait nine times as common: https://arxiv.org/pdf/2603.14273 (reference and summary). The proof is ours.
- Kidney stones: see M11-ch03.md, same numbers.
- Problem 19 (flu shot, summer) and Problem 10 (light babies) describe known patterns with no numbers of real studies; the numbers in Problem 10 are invented and say so.
- Everything else is invented or simulated: talents, course, speed limit, scholarship, offers, job training, fields, shops, energy checks, drug types, matched units.
- All numbers computed with Octave 8.4 and NumPy/SciPy. Not run in MATLAB.

## Project
- All data are SIMULATED by project/helisim.m (drops.txt with rng(3), confirm.m with rng(4)); the text, the answers and the files say so. No paper was dropped.
- The simulator's steady speed is sqrt(2 m g/(rho C A)) with an effective C = 0.35 and a rotor disc of radius L, chosen so that the times have a believable size. For comparison: Box, "Teaching engineers experimental design with a paper helicopter": averages of about 2.6 and 3.3 s from about 12 feet, long wings better: https://williamghunter.net/george-box-articles/teaching-engineers-experimental-design-with-a-paper-helicopter (not cited in the text). Tumbling, day, copy and trend are our inventions.
- Checked by 1,000 simulated complete projects: the ten new drops fall inside the prediction interval in 97.5%, the design 12 cm, 4 cm, no clip is chosen in 99.4%.
