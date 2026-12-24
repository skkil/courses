# Sources of Volume M7, Differential Equations

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- US census 1790 to 2020 (1.8, Figure): Wyoming Economic Analysis Division, ai.wyo.gov, "U.S. Decennial Census Population: 1790 to 2020" (1830 as 12.86 and 1840 as 17.06 million), compared with openstax.org, US History, appendix F. Rounded to 0.01 million.
- Cod off Newfoundland (1.7): The Canadian Encyclopedia, "Cod Moratorium of 1992" (810,000 tons in 1968, groundfish catch, most of it cod; about 1 percent of the peak spawning biomass in 1992; ban on July 2, 1992).
- Verhulst 1838: MacTutor and Wikipedia, checked for the old Volume 12 (books/SOURCES.md).
- Reasons for US growth after 1940 (births, longer lives, immigration): general knowledge, no number used.
- Outside air 420 ppm CO2 (Problem 9): today's level, rounded; 0.6 m^3 per hour for 30 people at rest: about 20 L per person, Engineering ToolBox (books/SOURCES.md).
- Invented: the fishery r = 0.8, K = 10, the sea birds, tank, coffee, engine, drug, illness, cooling table (Problem 18), insects.
- All numbers computed with Python (scipy) and Octave 8.4. Not run in MATLAB.

## Chapter 2
- odeset: RelTol 1e-3, AbsTol 1e-6, step accepted if |e| <= max(RelTol*|y|, AbsTol), Refine 4 for ode45: uk.mathworks.com/help/matlab/ref/odeset.html.
- Baumgartner, October 14, 2012 (Problem 14): FAI, fai.org/node/53039 (exit 38,969.4 m, 1,357.6 km/h = 377.1 m/s). The time of the largest speed differs between sources and isn't quoted.
- RK4 stability limit 2.785: computed.
- Row counts of ode45 (12,000) and ode15s (76): Octave 8.4; MATLAB not run. Octave's ode15s fails for this equation from y(0) = 0, so the lab starts from y(0) = 1.
- Invented: the season of the fleet, thermometer, pump, outbreak rates (beta 1.6, gamma 0.4).
- All numbers computed with Python (scipy) and Octave.

## Chapter 3
- Tacoma Narrows bridge, broke November 7, 1940, twisting motion, no simple resonance, the motion itself drove the forces: https://www.aps.org/apsnews/2016/11/collapse-of-tacoma-narrows-bridge
- Copper conducts heat with 390 to 401 W/(m K), rounded to 400: https://engineeringtoolbox.com/thermal-conductivity-metals-d_858.html
- Pendulum, beam and rod equations are standard mechanics. All numbers were recomputed (Python, Octave 8.4). Not run in MATLAB. audiorecorder and audioread are described from the manuals and were not tried with a microphone.
- Invented or typical: swing, car, bell, kitchen scale, building, circuit, radio, ship, crane, shelf, machine.

## Chapter 4
- Lorenz equations, 1963, heated air, 10, 28, 8/3: https://en.wikipedia.org/wiki/Lorenz_system
- Largest Lyapunov exponent of the Lorenz equations, 0.9056 (we write about 0.9): literature value quoted in https://arxiv.org/pdf/1706.05882 ; our lab measures 0.85 to 0.91.
- Lewis Fry Richardson's model of an arms race; van der Pol's equation: English Wikipedia, read December 2026 (books/SOURCES.md, volume 12).
- All numbers were recomputed (Python, Octave 8.4). Not run in MATLAB.
- Invented: tanks, foxes and rabbits, algae, medicines, lakes, machine with damper, town, mice and owls, finches.

## Project
- Daily counts of boys in bed, January 22 to February 4, 1978 (3, 8, 26, 76, 225, 298, 258, 233, 189, 128, 68, 29, 14, 4): read at https://pmplewa.github.io/virus.html and in books/vol12-ordinary-differential-equations/project/school1978.csv (from the R package outbreaks, MIT License, copyright 2022 outbreaks authors, license text in project/DATA.md). First six values also at https://bjarkehautop.github.io/Website/projects/bayesian-disease.html
- 763 boys, 512 fell ill, graph in the British Medical Journal, March 4, 1978, 1:587, numbers read from the graph for De Vries et al., A Course in Mathematical Biology, SIAM 2006: https://search.r-project.org/CRAN/refmans/outbreaks/html/influenza_england_1978_school.html and https://search.r-project.org/CRAN/refmans/pomp/html/bsflu.html
- Study of 2024 (Avilov and others, 1978 English boarding school influenza outbreak): https://ira.lib.polyu.edu.hk/handle/10397/110074 . It also finds that simple models let nearly all boys fall ill, against 512.
- All results: our files in project/, Octave 8.4 (window tried with the qt toolkit). Not run in MATLAB.
