# Sources of Volume M4, Calculus II

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Problem 18, Euler spiral (clothoid) as a transition between straight road and bend, curvature proportional to length: https://en.wikipedia.org/wiki/Euler_spiral , https://en.wikipedia.org/wiki/Track_transition_curve
- Problem 12, 230 V is the effective (rms) value of the mains voltage: https://en.wikipedia.org/wiki/IEC_60038 ; peak 230 sqrt(2) = 325 V calculated
- Si(pi) = 1.851937, erf values, Euler's constant: computed (SciPy, Octave).
- Invented: speeds of the takeoff (3t - 0.02t^2 and the noisy table of the lab), braking train, flood, charger, phone sensor, metal with c(T), pump.

## Chapter 2
- Liouville's work on antiderivatives, 1833 to 1841 ("in the 1830s" in the text): https://en.wikipedia.org/wiki/Liouville%27s_theorem_(differential_algebra)
- Mars: mean radius 3,389.5 km, gravity 3.73 m/s2, escape velocity 5.03 km/s: https://nssdc.gsfc.nasa.gov/planetary/factsheet/marsfact.html
- Half-life of carbon-14 about 5,730 years: see M1-ch01.md
- Size of a water molecule about 0.3 nm: common value, no page read.
- The name "Gabriel's horn" (only in the index): https://en.wikipedia.org/wiki/Gabriel%27s_horn
- Invented: storm basin, tablet, oil tank, yeast, reaction. Program printouts in Problem 16: calculated.

## Chapter 3
- Halley: e 0.967, perihelion 0.587 AU, a 17.94 AU, T 76.1 years: https://nssdc.gsfc.nasa.gov/planetary/factsheet/cometfact.html . a 17.737 AU and T 74.7 years for the 2061 orbit, speed 0.91 km/s at aphelion: https://en.wikipedia.org/wiki/1P/Halley . The book uses a = 17.8 (between the two) and T = a^1.5 = 75.1 years. Positions in the lab are calculated from this orbit.
- Mars, a = 1.524 times the Earth's (Problem 16): https://nssdc.gsfc.nasa.gov/planetary/factsheet/marsfact.html
- Kepler, 1613, wine merchant with a rod, best cylinder 0.6046 d^3 (Problem 18): https://mathworld.wolfram.com/KeplersWineBarrelProblem.html, https://old.maa.org/press/periodicals/convergence/kepler-the-volume-of-a-wine-barrel
- Ramanujan's approximation for the ellipse (Problem 17): standard formula, its errors computed.
- Invented or typical values: barrel, hill, tank, life ring, train curve and flange, dish, lens, bowl, tent, power line, window, microphones, paper roll, water clock.

## Chapter 4
- Machin 1706, 100 decimals of pi (Problem 12): pi314.net/eng/machin.php.
- Pendulum period as an elliptic integral, zeta(1.5) in the physics of cold gases: standard.
- Brick counts 4, 31, 227 and 272,400,600, all sums, Euler's constant, zeta(1.5), the integral of x^(-x): computed (Python, sympy, mpmath, Octave).
- Prize fund, clock, die: invented numbers.
- Project: all numbers computed in Octave 8.4 (files in project/). Not run in MATLAB.
