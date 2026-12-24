# Sources of Volume M6, Calculus III

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Example 1.3, wind chill (13.12, 0.6215, 11.37, 0.3965, exponent 0.16; T in deg C, v in km/h): https://jhanley.biostat.mcgill.ca/c609/material/CanadaWindChill.pdf ; valid for T <= 0 and v >= 5 km/h, table value -20 at -10 and 30 km/h: https://www.canada.ca/en/services/environment/weather/severeweather/wind-chill-index.html
- Problem 6: 6.5 deg C per 1000 m is the lapse rate of the International Standard Atmosphere (standard value, page not opened).
- Problem 9: body surface area sqrt(height*weight/3600), R. D. Mosteller, N Engl J Med 1987;317:1098: https://pubmed.ncbi.nlm.nih.gov/3657876/
- Problem 10: most slab avalanches start on slopes between 30 and 50 degrees: https://avalanche.org/avalanche-encyclopedia/terrain/slope-characteristics/slope-angle/
- Problem 14: Mars, eccentricity 0.0934 (J2000): https://nssdc.gsfc.nasa.gov/planetary/factsheet/marsfact.html
- Problem 15: WGS84 ellipsoid a = 6378.137 km, b = 6356.752 km, the two latitudes differ by at most 11.5 minutes near 45 degrees: https://en.wikipedia.org/wiki/Latitude (0.1917 degrees and 21.3 km calculated with the rounded axes)
- Problem 17: water at 20 deg C, thermal expansivity 0.207e-3 per K, isothermal compressibility 0.4589 per GPa: https://water.lsbu.ac.uk/water/data1.html
- Invented: landscape and map, fog hill, robot arm, table of heights, masts, ink (D = 5e-10 m^2/s is a chosen value, no source found), points for the line, lab landscape. The wind around a pillar is the standard flow without friction.
- All numbers of text, lab, problems and answers computed again (sympy, numpy, Octave 8.4). Not run in MATLAB.

## Chapter 2
- No outside data, dates or names of fact in this chapter.
- Invented: workshop, trail, mountain, chimney, reaction yield, shelter, generators, survey, pipes, magnets, network, the lab landscape.
- All numbers of text, lab, problems and answers computed again (sympy, scipy, Octave 8.4). Not run in MATLAB, where the counts of starts for each valley may differ a little.

## Chapter 3
- Lambert's equal-area cylindrical map, 1772: https://en.wikipedia.org/wiki/Lambert_cylindrical_equal-area_projection (that areas are kept is shown in Problem 12). Mercator's area factor 1/cos^2 is calculated in the same problem.
- Earth: mass 5.9722e24 kg, radius 6,371 km, moment of inertia factor I/MR^2 = 0.3308, printed as 0.331: https://nssdc.gsfc.nasa.gov/planetary/factsheet/earthfact.html
- Standard physics, not looked up: parabolic speed in slow tube flow, shape of spinning water, ideal Carnot cycle with exponent 1.4.
- Invented: county and rainfall (labs/raindata.m, the text says so), planet, lake table, pit, pond, buses, hammer, tank.

## Chapter 4
- Earth's magnetic field 30 to 60 microtesla at the surface: https://en.wikipedia.org/wiki/Earth%27s_magnetic_field
- Clamp meter, and net current zero for a two-wire cable: https://en.wikipedia.org/wiki/Current_clamp
- Thermal diffusivity of iron 23 mm^2/s = 0.23 cm^2/s: books/SOURCES.md (Wikipedia, checked December 2026).
- Standard values: mean Earth radius 6,371 km (so one degree of latitude is 111,195 m), G = 6.674e-11 SI, mu_0 = 4 pi 1e-7.
- Invented: sled, skier, runner's wind, springs, flow meters, net, field corners, groundwater, swim ring, roof and rain, compost (s = 40 W/m^3, lambda = 0.3 W/(m K)), exchange rates, planet (the model of Chapter 3).

## Project
- project/heights.mat: heights of Mount Washington, New Hampshire. U.S. Geological Survey, 3D Elevation Program, 1/3 arc-second model, tile n45w072, published July 29, 2026, public domain. Made from vol09-multivariable-and-vector-calculus/project/heights.tif (cut to 7 x 4.4 km, resampled to 10 m in EPSG:26919, rounded to 0.1 m): rows turned so that y grows to the north, local coordinates x = 0..6990 m, y = 0..4390 m. Details in books/SOURCES.md. The USGS has not reviewed or endorsed the book or the route.
- Downloads free and without account: https://www.usgs.gov/faqs/what-types-elevation-datasets-are-available-what-formats-do-they-come-and-where-can-i-download (names apps.nationalmap.gov/downloader)
- Copernicus GLO-30 worldwide, free license, registration needed: https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM
- Figure: contours of the grid after light smoothing (Gauss, 20 m), walks from project/check_walk.m.
