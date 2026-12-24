# Sources of Volume M10, Probability

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Craps, pass line: 7 or 11 wins at once, 2, 3, 12 loses, otherwise point against 7; won with 49.29 percent: https://www.vegasinsider.com/casinos/craps/odds/ . 244/495 computed.
- Poker hands, 2,598,960 and 3,744: computed.
- Table tennis at 10:10: serve changes after every point, two points ahead wins (Laws 2.11 and 2.13.3 of the ITTF: https://tabletennisengland.co.uk/content/uploads/2024/07/Laws-2023-24-July-24.pdf , also https://www.usatt.org/officials/basic-rules-of-table-tennis ; read December 24, 2026).
- Names used without dates: Buffon's needle, Bertrand's paradox, Monty Hall problem, Borel-Cantelli, Polya's urn, prosecutor's error (general knowledge).
- Birthdays aren't evenly spread: not stated in the text, 365 equal days is given as an assumption.
- Invented: the illness and its test, pumps, trace at a crime scene, links, lab tests, trucks, suitcase, essay detector, spam ratios, gene with 1 in 25, database search.
- All numbers computed exactly (Python) and by simulation (Octave 8.4). Not run in MATLAB.

## Chapter 2
- No outside data. St. Petersburg game: name only, no date.
- Function name simlaw instead of simulate: MATLAB's Econometrics Toolbox has simulate (from memory, no page read).
- Invented: buses, chips, resistors, bags, airline (186 tickets, 180 seats, 5 percent), blood pools, machine, server, flower shop, bills, courses, rare illness, fund, records.
- "Weak boards run some days in the factory before they are sold" (Problem 20, burn-in): general engineering knowledge, no page read.
- All numbers computed exactly (Python) and by simulation (Octave 8.4). Not run in MATLAB.

## Chapter 3
- Heights of fathers and daughters, Pearson and Lee, 1,376 pairs: fathers 67.7 in (SD 2.8), daughters 63.8 in (SD 2.7), correlation 0.52: https://kbroman.org/teaching_old/labstat/fourth/notes14.pdf (gives the year 1906; the paper on fathers and sons is of 1903, https://chance.amstat.org/?p=7615). In cm: 172.0 (7.1), 162.1 (6.9). The text rounds to 172, 162, 7, 7, 0.5 and says so; "first years of the 20th century" covers both years. The conditional numbers (169 cm, 6.1 cm) are calculated from the normal model, not read from the data.
- Names only, no dates: Markov, Chebyshev, Chernoff, Hoeffding, Box and Muller, Cauchy.
- Invented: download, router, insurer, shop, repairs, funds, holes and shafts, elevator, thermometer, help line, storms, wind, tests in school, servers.
- Pairs in the lab and in the figure are simulated (rng(1); Python seed 4 for the dots).
- All numbers computed exactly (sympy, Python) and by simulation (Octave 8.4). Not run in MATLAB.

## Chapter 4
- Constant in the Berry-Esseen bound for independent copies below 0.4748 (text: 0.48): I. Shevtsova, abstract at https://arxiv.org/abs/1111.6554
- American roulette: 18 red of 38 pockets, general knowledge.
- Mean distance of two random points in a unit square 0.5214: known closed form (2 + sqrt 2 + 5 ln(1 + sqrt 2))/15, evaluated and simulated.
- Invented: seeds, cable, thermometer, signal, web pages, molecule (1,000 pushes a second of 0.5 micrometers, a toy model).
- All numbers computed exactly (Python) and by simulation (Octave 8.4). Not run in MATLAB.

## Chapter 5
- labs/prose.txt: about 640 sentences without formulas, taken by a script from our own Volumes M1 to M7 (state of December 24, 2026). No outside text.
- Name only, no date: Metropolis. American roulette: 18 of 38, general knowledge.
- Invented: server, gym, bikes, machine, buffer, course, insurance, radio channel, customers.
- All numbers computed exactly (sympy) and with Octave 8.4. Not run in MATLAB.

## Project
- THE LOG IS SIMULATED: project/makelog.m (geometric gaps with mean 60 s, services with mean 42 s, rng(7)). The text and the file say so. Nobody was observed.
- Queue in one-second slots: all formulas derived in the text and the answers, checked with a 201-state matrix and by simulation.
- Pass rule (at least 16 of 20 runs): 18, 18, 18 with our files and rng(1). In 60 repetitions with other random numbers a correct program passed all three in 58 (coverage of the single bars 94 to 95 percent).
- Not run in MATLAB.
- Second reader: queue solved and simulated again with programs of our own (number present, second by second: 2.80, exact 2.75; wait, customer by customer: 127.3 s, exact 127.0). Corrected: b = 0.02154, worse case 368 s, 10 percent shorter services 80.2 s.
