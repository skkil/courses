# Sources of Volume M1, Foundations

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Preface
- Octave 11.3 current, installer for Windows, Homebrew or MacPorts on a Mac: https://www.octave.org/download (December 24, 2026)
- MATLAB Online basic, free, 20 hours a month: https://www.mathworks.com/products/matlab-online/matlab-online-versions.html

## Chapter 2
- Platinum sensor, A = 3.9083e-3, B = -5.775e-7, valid 0 to 850 C, table values 119.40 (50 C), 138.51 (100 C), 247.09 (400 C), 390.48 (850 C): Kongsberg data sheet on IEC 751, https://www.kongsberg.com/globalassets/maritime/km-products/product-documents/tsiec751_ce.pdf ; coefficients also NI, https://www.ni.com/docs/en-US/bundle/daqhelp/page/rtdtypes.html
- Volume of 1 kg of water, 0 to 8.5 C (figure): computed with the equation of Kell (1975), quoted in J. Res. NIST 97 (1992) 335, https://nvlpubs.nist.gov/nistpubs/jres/097/jresv97n3p335_a1b.pdf . The scan was hard to read; denominator coefficient 16.879850e-3 used. Computed values agree with OpenStax Chemistry, Appendix E (999.8395 at 0 C, 999.9720 at 4 C) and the NIST paper's 6, 8, 10 C.
- Standard atmosphere, 15 C at sea level, 6.5 C per km up to 11 km: https://en.wikipedia.org/wiki/ISO_2533
- Speed of sound 331.3 + 0.606 T: https://sengpielaudio.com/TemperatureSound.htm
- Tax brackets, exchange office, garage, spring, theater, magnetic sensor: invented numbers.

## Chapter 3
- Secret sharing, secret as q(0), 1979, arithmetic modulo a prime: A. Shamir, How to Share a Secret, Comm. ACM 22 (11), 1979, https://www.cs.tau.ac.il/research/benny.chor/Shamir.html
- Type J thermocouple, 0, 5.269, 8.010, 10.779, 16.327, 21.848 mV at 0, 100, 150, 200, 300, 400 C: https://www.classe.cornell.edu/~dms79/D-lineNotes/components/Thermocouple-J.pdf
- Chairs, ramp, tank, box and the eleven measured points: invented numbers.

## Chapter 4
- Half-life of carbon-14: about 5,730 years; 5,700 +- 30 accepted today; correction for changing carbon-14 in the air: https://en.wikipedia.org/wiki/14C_date . (TUNL recommends 5,686 +- 40: https://nucldata.tunl.duke.edu/nucldata/GroundStatedecays/14C.shtml)
- Planets, distance and orbital period as ratios to the Earth: NASA, https://nssdc.gsfc.nasa.gov/planetary/factsheet/planet_table_ratio.html
- One step of earthquake magnitude is 32 times the energy: USGS, https://www.usgs.gov/programs/earthquake-hazards/earthquake-magnitude-energy-release-and-shaking-intensity
- US population 1790, 1860, 1910, 2020: census counts, https://ai.wyo.gov/divisions/economic-analysis/demographic-information/u-s-census-population-1790-to-2020
- Mass of an E. coli cell, 1 pg: https://bionumbers.hms.harvard.edu/bionumber.aspx?id=101789 . Division every 20 minutes in rich broth: common textbook value, no page read.
- Decibel formula, reference 1e-12 W/m2, conversation 60 dB: https://openbooks.lib.msu.edu/collegephysics1/chapter/sound-intensity-and-sound-level
- Invented: drug table, taxi table, coffee, loan, lake, pumps, drag and colony tables.

## Chapter 5
- Mean radius of the Earth 6,371 km: NASA, https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- High waters 12 h 25 min apart: NOAA, https://oceanservice.noaa.gov/education/tutorial_tides/tides05_lunarday.html
- Nautical mile, one sixtieth of a degree of latitude, about 1,853 m: https://rmg.co.uk/stories/topics/nautical-mile
- Monthly mean temperatures of Seoul, 1991 to 2020: https://en.wikipedia.org/wiki/Climate_of_Seoul (the Japan Meteorological Agency lists values within 0.1 degrees)
- Archimedes, 6 to 96 sides, 3 10/71 < pi < 3 1/7: https://www.pbs.org/wgbh/nova/archimedes/pi.html
- Invented: harbor, tide table and gauge readings, wind turbine, bicycle, earthquake stations.

## Chapter 6
- No looked-up facts. Speed of light 3.0e8 m/s and mains 230 V, 50 Hz are standard values. All measurements in examples and problems are invented.

## Chapter 7
- Retroreflectors of Apollo 11, 14, 15, still in use, distance to a few millimeters: https://www.nasa.gov/solar-system/the-apollo-experiment-that-keeps-on-giving/
- Seoul 37.57 N 126.98 E, Cairo 30.06 N 31.25 E: https://time-ok.com/coordinates
- Earth volumetric mean radius 6371.000 km: https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- Mean distance of the Moon 384,000 km (rounded) and bicycle reflectors as corner cubes: common knowledge, not looked up
- All other data (drones, sail, roof, spring, ratings) invented for the problems

## Chapter 8
- Cardano, Ars Magna 1545; Bombelli, L'Algebra 1572, x^3 = 15x + 4 with sqrt(-121), cube roots 2 +- i: O. Merino, A Short History of Complex Numbers, 2006, https://math.mit.edu/~dunkel/Teach/18.04_2019S/historic/Merino_2006.pdf
- Butterworth filter: roots equally spaced on a circle, left half only; order 3 (s+1)(s^2+s+1); order 4 (s^2+0.765367s+1)(s^2+1.847759s+1): https://en.wikipedia.org/wiki/Butterworth_filter (factors recomputed)
- Octave: latest stable 11.3.0 (released 2026-06-01), Windows installer, macOS via Homebrew or MacPorts, Linux packages: https://octave.org/download, read 2026-12-24
- MATLAB Online basic, 20 hours per calendar month: https://ch.mathworks.com/products/matlab-online/matlab-online-versions.html, read 2026-12-24
- Invented examples: ambulance stations, wind turbine (hub 80 m, blade 50 m), motor 30 + 40i ohms, robot arm, antennas, photo app, drone. 325 V is the peak of 230 V (230 sqrt 2 = 325.3).
