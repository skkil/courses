# Sources of Volume M9, Engineering Mathematics II - Fields and Complex Variables

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Diffusivity of steel with 1% carbon 11.72 mm^2/s (we use 12), copper 111 to 117, water 0.143 mm^2/s: https://en.wikipedia.org/wiki/Thermal_diffusivity . k = 45 W/(m K) and C = 3.75 MJ/(m^3 K) fit a = k/C (handbook sizes, used as given numbers).
- Heat transfer coefficients: air some tens, forced water 50 to 10,000 W/(m^2 K): https://www.engineeringtoolbox.com/convective-heat-transfer-d_430.html and https://engineersedge.com/heat_transfer/convective_heat_transfer_coefficients__13378.htm . h = 3000 (spray) and h = 40 (moving air) are given numbers of this size.
- Guitar: scale length 650 mm: https://www.siccasguitars.com/blogs/stories/classical-guitar-scale-length . A string 110 Hz = 440/4. The tension 60 N is a given number.
- Given numbers without a source ("take"): concrete, soil a = 5e-7, potato, crane rope, insulation k = 0.040, plankton patch, heat of young concrete. Invented: table of Problem 19 (exact values 40 + 2(x^2 - y^2) + 3xy with one mistake).
- All numbers recomputed with Octave 8.4 and Python/SciPy. Not run in MATLAB. The sound of pluck.m was calculated, but nobody has listened to it.

## Chapter 2
- Frequency ratios of an ideal round membrane 1, 1.594, 2.136, 2.296, 2.653, 2.918 (last digit rounded differently; ours are calculated from the zeros): https://www.johndcook.com/blog/2016/04/28/the-acoustics-of-kettledrums/
- Measured kettledrum, ratios 1.00, 1.504, 1.742, 2.00, 2.245, 2.494 (Benade's measurements) against ideal 1.00, 1.35, 1.67, 1.99, 2.30, 2.61: https://hyperphysics.gsu.edu/hbase/Music/timpani.html . The page names the modes P, Q, R, S, T, U; that they are (1,1) to (6,1) is our reading, because the ideal ratios j_m1/j_11 = 1.340, 1.665, 1.980, 2.289, 2.593 fit. The effect of the air around and inside the drum: both pages.
- Chalk and other brittle shafts break perpendicular to the largest pull, ductile steel by shear: https://web.mst.edu/jthomas/classes/2211/lessons/torsion/fracture/index.html . The angle of 45 degrees is calculated.
- Diffusivity of water 0.143 mm^2/s, used for soup and potato: https://en.wikipedia.org/wiki/Thermal_diffusivity
- E = 200 GPa and nu = 0.30 for steel: usual handbook values, given numbers.
- Given or invented numbers: drum skins, can, loads, shear limit 125 MPa, h = 10 W/(m^2 K), plate of 2 kg.
- All numbers recomputed with SciPy and Octave 8.4. Not run in MATLAB. The drum sound was calculated, but nobody has listened to it.

## Chapter 3
- Cauchy-Riemann, Cauchy, Laurent, Liouville, Blasius, Joukowski, Mercator: names of standard results only, no dates in the text.
- Bernoulli's equation and the lift rho U Gamma: standard fluid mechanics; the lift is derived in Problem 24 from Bernoulli's equation.
- "Until in real air the flow breaks away": no angle is quoted.
- Invented: well and groundwater (0.050 m/day, 40 m^3 a day), copper track (0.50 mOhm per square is what a foil of about 35 micrometers has), wedge, slab, cylinder, glider, pipe off its center.
- All numbers were recomputed (sympy, Python, Octave 8.4). Not run in MATLAB. That MATLAB returns the principal value for (-8)^(1/3) was tried in Octave only.

## Chapter 4
- Parabola of invlap.m, z = N(0.1309 - 0.1194 th^2 + 0.2500 i th): L. N. Trefethen, J. A. C. Weideman, T. Schmelzer, "Talbot quadratures and rational approximations", BIT Numerical Mathematics 46 (2006), equation (3.1), read at https://scispace.com/pdf/talbot-quadratures-and-rational-approximations-suo2olv51x.pdf
- Jordan, Rouche, Bromwich, Nyquist: names of standard results only, no dates.
- Invented or typical: antenna with a late sensor, tanks, reactor, microscope table, floor heating (d = 15 cm), concrete a = 7e-7 m^2/s, soil a = 5e-7 m^2/s.
- All numbers were recomputed (sympy, mpmath, numpy, Octave 8.4). Not run in MATLAB.

## Project
- THE READINGS ARE SIMULATED: project/makereadings.m (Bessel series with loss, h = 8.3 W/(m^2 K), gradual rim, fixed errors with a standard deviation of about 0.3 degrees). The text and the files say so. No plate was measured.
- Carbon steel at 20 C: 54 W/(m K) with 0.5% C, 43 with 1% C: https://engineeringtoolbox.com/thermal-conductivity-metals-d_858.html
- Air in free convection 2 to 25 W/(m^2 K), so 8.3 is a believable value: https://pages.mtu.edu/~fmorriso/cm3120/typical_values_heat_transfer_coefficient.pdf
- All results: our files in project/ (check_plate.m), Octave 8.4. Not run in MATLAB.
