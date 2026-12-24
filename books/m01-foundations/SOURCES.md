# Sources of Volume M1, Foundations

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Planets, distance from the Sun and orbital period as ratios to the Earth: NASA, https://nssdc.gsfc.nasa.gov/planetary/factsheet/planet_table_ratio.html
- Platinum sensor, A = 3.9083e-3, B = -5.775e-7, valid 0 to 850 C: Kongsberg data sheet on IEC 751, https://www.kongsberg.com/globalassets/maritime/km-products/product-documents/tsiec751_ce.pdf ; coefficients also NI, https://www.ni.com/docs/en-US/bundle/daqhelp/page/rtdtypes.html
- Secret sharing, secret as q(0), 1979, arithmetic modulo a prime: A. Shamir, How to Share a Secret, Comm. ACM 22 (11), 1979, https://www.cs.tau.ac.il/research/benny.chor/Shamir.html
- Half-life of carbon-14, about 5,730 years (5,700 +- 30 accepted today): https://en.wikipedia.org/wiki/14C_date
- Mass of an E. coli cell, 1 pg: https://bionumbers.hms.harvard.edu/bionumber.aspx?id=101789 . Division every 20 minutes: common textbook value, no page read.
- Decibel formula, reference 1e-12 W/m2: https://openbooks.lib.msu.edu/collegephysics1/chapter/sound-intensity-and-sound-level
- "Kepler's third law" is common knowledge, not looked up. Speed of sound 340 m/s and 4.9 t^2 in Problem 8 are standard values.
- Invented: tax, water jet, boxes, fence, loan, drug and taxi tables, battery, magnetic sensor, chairs, savings, drag and colony tables, eleven measured values.

## Chapter 2
- Mean radius of the Earth 6,371 km (Problem 9): NASA, https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- Monthly mean temperatures of Seoul, 1991 to 2020 (lab): https://en.wikipedia.org/wiki/Climate_of_Seoul (the Japan Meteorological Agency lists values within 0.1 degrees)
- Main tide of the Moon, 28.984104 degrees an hour, which is 12.42 h (quick question 2.5): NOAA, https://www.tidesandcurrents.noaa.gov/harcon.html?id=9415102
- Archimedes, 6 to 96 sides, 3 10/71 < pi < 3 1/7 (Problem 21): https://www.pbs.org/wgbh/nova/archimedes/pi.html
- Standard values without a source: mains 230 V and 50 Hz.
- Invented: tide table, hum and high tone, tower, target, loudspeaker delay, belt, wind turbine, harbor and bay, robot arm, ramp, river points.

## Chapter 3
- Retroreflectors of Apollo 11, 14, 15, still in use, distance to a few millimeters: https://www.nasa.gov/solar-system/the-apollo-experiment-that-keeps-on-giving/
- Seoul 37.57 N 126.98 E, Cairo 30.06 N 31.25 E: https://time-ok.com/coordinates
- Earth volumetric mean radius 6371.000 km: https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- Mean distance of the Moon 384,000 km (rounded), bicycle reflectors as corner cubes, equinox around March 20, sky turning 15 degrees an hour: common knowledge, not looked up
- All other data (robot, drones, sail, roof, spring, ratings) invented for the problems

## Chapter 4
- Cardano, Ars Magna 1545; Bombelli, L'Algebra 1572, x^3 = 15x + 4 with sqrt(-121), cube roots 2 +- i: O. Merino, A Short History of Complex Numbers, 2006, https://math.mit.edu/~dunkel/Teach/18.04_2019S/historic/Merino_2006.pdf
- Butterworth filter: roots equally spaced on a circle, left half only; order 3 (s+1)(s^2+s+1): https://en.wikipedia.org/wiki/Butterworth_filter (factors recomputed)
- Invented examples: wind turbine (hub 80 m, blade 50 m), motor 30 + 40i ohms, robot arm, antennas, photo app, plot of land, drone. 325 V is the peak of 230 V (230 sqrt 2 = 325.3).
- Project: the observatory is invented; all test numbers recomputed with project/check_building.m
