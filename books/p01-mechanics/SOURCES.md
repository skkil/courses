# Sources of Volume P1, Mechanics

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- SI units, fixed constants since May 20, 2019: https://www.bipm.org/en/measurement-units/
- Earth: equatorial radius 6378.137 km, sidereal rotation 23.9345 h (86,164 s): NASA Earth fact sheet, https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- Friction coefficients (rubber on dry and wet concrete, wood on wood), rounded typical values: OpenStax College Physics, Table 5.1, read at https://openbooks.library.umass.edu/hatchp131introphysics1/chapter/friction
- Drag coefficients: ball 0.47 and upright person 1.0 to 1.3, https://en.wikipedia.org/wiki/Drag_coefficient ; car about 0.3: general value, engineeringtoolbox.com/drag-coefficient-d_627.html (listed in the search, page not read).
- phyphox (RWTH Aachen University) named as a tool: books/SOURCES.md, Volume 8.
- g = 9.81 m/s^2, air 1.2 kg/m^3: usual rounded values.
- Invented or rough: masses and areas of mouse, person and horse (chosen near real ones), all other situations, the readings in Section 1.1 and Problem 19, the elevator record labs/ch01_elevator.txt (rise 12.4 m, bias 0.04 m/s^2, noise 0.03 m/s^2, made with a random generator).
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Chapter 2
- Speed change needed for a low orbit, 9.3 to 10 km/s with losses ("more than 9 km/s"): https://en.wikipedia.org/wiki/Delta-v_budget
- Argon, epsilon/k = 120 K and sigma = 0.34 nm (Problem 10, called "about right"): https://wiki.ch.ic.ac.uk/images/6/63/Red_units_equantion_mate.docx (search result), usual textbook values.
- Mass ratio alpha particle to electron 7294.3 (Problem 23): CODATA 2022.
- Scattering of alpha particles by Geiger, Marsden and Rutherford: books/SOURCES.md, Volume 8.
- Speed changes at Mars 2.65 km/s (Quick question 2.8): calculated, see the project.
- Gasoline 34 MJ per liter, efficiency 25%: usual rounded values.
- Invented: skater, truck, car (f = 150 N, k = 0.40 kg/m), crash and airbag times, bullet, rocket of 100 t, climber, drone, bounce times.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Chapter 3
- Gyrobus (flywheel, 3,000 turns a minute, 1950s; 1,500 kg and 1.6 m diameter): Wikipedia "Gyrobus", read for Volume 8, line in books/SOURCES.md. The bus's name isn't printed.
- Falling cat (Marey, Kane and Scher): Wikipedia, as in books/SOURCES.md. The numbers a and 9a are invented.
- Hubble turns with reaction wheels: Wikipedia "Reaction wheel", as in books/SOURCES.md. The telescope with 80,000 kg m^2 is invented.
- Earth: mass 5.9722e24 kg, radius 6,371 km, I/MR^2 = 0.3308, rotation 23.9345 h, orbit 149.6 million km: NASA Earth Fact Sheet, https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html (spin 5.86e33, orbital part 2.66e40 kg m^2/s calculated; for the spin C = 8.034e37 kg m^2)
- Precession of the Earth's axis, 25,800 years: Wikipedia "Axial precession", as in books/SOURCES.md
- Yo-yo de-spin of satellites (Problem 24) is a real method: https://en.wikipedia.org/wiki/Yo-yo_de-spin (the result was derived here)
- ch03_cans.txt, ch03_gyro.txt: made up with random errors, and said so in the text. All other numbers in examples and problems are invented or typical.

## Chapter 4
- G = 6.67430(15)e-11; GM of the Sun, Earth, Moon, Mars, Jupiter; 1 AU; c: JPL Solar System Dynamics, Astrodynamic Parameters, https://ssd.jpl.nasa.gov/astro_par.html
- Earth (radius 6,371 km, density 5,514, orbit 147.1 and 152.1 million km), Moon (384,400 km, 27.3217 days, 7.346e22 kg, radius 1,737.4 km), Mars (227.956 million km, 686.98 days, radius 3,389.5 km), Jupiter (1.898e27 kg), Mercury (57.909 million km, 0.2056, 87.969 days), Pluto and Charon (19,596 km, 6.3872 days, 1.586e21 kg, radius 1,188 km): NASA Planetary Fact Sheets, https://nssdc.gsfc.nasa.gov/planetary/factsheet/
- Semi-major axes of the planets in AU: https://ssd.jpl.nasa.gov/planets/approx_pos.html
- Newton's test with the Moon (fall in a minute against fall in a second, 60 Earth radii): https://www.dioi.org/kn/newtonmoontest.htm
- Cavendish 1798 (balls of 158 and 0.73 kg, 225 mm, result 1% off): https://en.wikipedia.org/wiki/Cavendish_experiment
- Core of the Earth 1.94e24 kg: arXiv 2203.01065, as in books/SOURCES.md
- Halley's comet, orbit of its return in 2061 (0.593 AU, a = 17.74 AU; the return in 2061 and periods of 74 to 79 years: https://starwalk.space/en/news/halleys-comet): https://en.wikipedia.org/wiki/Halley%27s_Comet
- GPS orbits: https://en.wikipedia.org/wiki/Global_Positioning_System
- Phobos: 9,378 km and 0.3189 days, NASA Mars Fact Sheet as in books/SOURCES.md; about 2 m closer per century: https://www.nasa.gov/feature/goddard/phobos-is-falling-apart
- DART and Dimorphos: https://en.wikipedia.org/wiki/Dimorphos (periods, 1.187 km, 2.54e9 kg, 2.7 mm/s measured, 6.1 km/s); mass (2.7 +- 0.4)e9 kg: https://pmc.ncbi.nlm.nih.gov/articles/PMC12965290; periods 11.921 and 11.367 h: https://arxiv.org/html/2502.14990v1; DART's mass 579.4 kg: arXiv 2303.02248, as in books/SOURCES.md; the hit in September 2022: NASA news releases on DART
- The Moon moves away by 3.8 cm a year: https://www.jpl.nasa.gov/news/apollo-11-experiment-continues-to-return-valuable-data/
- Fastest neutron star, 716 turns a second: Wikipedia, as in books/SOURCES.md
- James Webb telescope near the outer point: Wikipedia, as in books/SOURCES.md
- Mercury's 43 seconds of arc and the year 1915: Wikipedia "Tests of general relativity" (common knowledge, not read again); the value is calculated here

## Chapter 5
- Broughton bridge, April 12, 1831, 74 men, badly forged bolt, order to break step: https://en.wikipedia.org/wiki/Broughton_Suspension_Bridge
- Millennium Bridge, London: got dampers; people who balance push sideways with the motion: books/SOURCES.md, Volume 8 (Wikipedia, December 2026). The numbers of Problem 22 (130 t, zeta 0.007, 75 N s/m for each walker) are assumed values.
- Hydrogen chloride: Morse values D = 7.40e-19 J, a = 1.87e10 per m and the measured 8.97e13 Hz: books/vol08-mechanics, Chapter 4 (NIST Chemistry WebBook, see books/SOURCES.md, Volume 8).
- g on the Moon 1.62 m/s^2: NASA Moon fact sheet (books/SOURCES.md, Volume 8).
- Steel 1.2e-5 per degree: usual rounded value.
- Invented: footbridge (40 t, 2.0 Hz, Q = 50, 250 N a step), record labs/ch05_band.txt (f = 1.60 Hz, Q = 25, noise 0.08 m/s^2, made with a random generator), ruler data, astronaut's chair, wine glass, tower.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Project
- GM of the Sun 1.32712440e11 km^3/s^2, Mars 42,828.4 km^3/s^2, 1 AU = 149,597,870.7 km: JPL, https://ssd.jpl.nasa.gov/astro_par.html
- Orbital elements and rates of the Earth-Moon barycenter and Mars, 1800 to 2050 (planet.m), and a = 1.5237 AU: JPL, Approximate Positions of the Planets, https://ssd.jpl.nasa.gov/planets/approx_pos.html
- Mars: radius 3,389.5 km, e = 0.0935, tilt 1.848 degrees, largest and smallest speed 26.50 and 21.97 km/s (planet.m gives 26.49 and 21.97): NASA Mars Fact Sheet, https://nssdc.gsfc.nasa.gov/planetary/factsheet/marsfact.html
- Launch dates of Curiosity (Nov 26, 2011, landed Aug 6, 2012), MAVEN (Nov 18, 2013), InSight (May 5, 2018): JPL press kit, https://www.jpl.nasa.gov/news/press_kits/mars_2020/landing/more_on_mars/
- Exhaust speed 4.4 km/s (hydrogen and oxygen), 100 tons, the errors and delays: typical or invented values
- All tables and curves were calculated with the files in project/ in Octave 8.4
