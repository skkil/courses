# Sources of Volume M13, Numerical Analysis

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- IEEE 754 double and single precision (1, 11 and 52 stored bits, 53 and 24 significant bits, rounding to nearest, ties to even): en.wikipedia.org/wiki/Double-precision_floating-point_format; members.loria.fr/PZimmermann/talks/module1.pdf (both opened by the second reader: 52 stored bits, 53 digits, exponents -1022 to 1023; the talk: precision 24 and 53, to nearest with ties to even is the default, correctly rounded + - x / sqrt). eps, realmax, realmin: checked in Octave 8.4.
- Patriot, Dhahran, February 25, 1991 (Problem 8): GAO report B-247094 / IMTEC-92-26, globalsecurity.org/space/library/report/gao/im92026.htm: clock in tenths of a second, 24-bit registers, 100 hours give 0.3433 s, Scud at about 3750 mph = 1676 m/s. "Cut off after 23 binary places" is our reading of the 24-bit register: it gives 9.54e-8 and 0.3433 s, as in the report's table. (Report opened again by the second reader: it says only "registers are only 24 bits long" and that the conversion "cannot be any more precise than 24 bits". So the problem now says "Suppose that 0.1 was cut off after 23 binary places". The battery had run "about" or "over" 100 hours.) The report's shift of 687 m rests on another calculation and isn't quoted.
- Colebrook's equation (Problem 11): 1/sqrt(f) = -2 log10(k/(3.7 D) + 2.51/(Re sqrt(f))), en.wikipedia.org/wiki/Darcy_friction_factor_formulae and calculators such as omnicalculator.com/physics/friction-factor (not readable there). Opened by the second reader with the same constants: ar5iv.arxiv.org/html/0810.5564 (eq. 1, Darcy-Weisbach factor) and www.engr.scu.edu/~emaurer/hydr-watres-book/water-flowing-in-pipes-energy-losses.html (eq. 4.4). Values k/D = 2e-4, Re = 1e5 invented.
- Invented: the masts, the robot arm, the scale readings, the comet's M = 0.05.
- All numbers computed with Python (mpmath) and Octave 8.4. MATLAB not run.

## Chapter 2
- Constant 5/384 for clamped cubic splines: C. A. Hall and W. W. Meyer, Optimal error bounds for cubic spline interpolation, J. Approximation Theory 16 (1976) 105-122, math.pku.edu.cn/teachers/litj/notes/numer_anal/CubicSplineErrorBounds.pdf.
- fdlibm: sine by a polynomial of degree 13 on [0, pi/4], relative error at most 2^-58: k_sin.c in Android's sources, android.googlesource.com/platform/external/fdlibm. Second reader opened www.netlib.org/fdlibm/k_sin.c and the same file of Sun's in Android's bionic, android.googlesource.com/platform/bionic/+/12c78bb/libm/src/k_sin.c.
- Half axes of the Earth (Problem 12), WGS 84: a = 6378.137 km, b = 6356.752 km: gisgeography.com/ellipsoid-oblate-spheroid-earth, epsg.org/ellipsoid_7030 (found by search; epsg.org didn't load). Opened by the second reader: desktop.arcgis.com/en/arcmap/10.6/map/projections/spheroids-and-spheres.htm (a = 6378137.0 m, b = 6356752.31424 m) and unoosa.org/pdf/icg/2012/template/WGS_84.pdf (a and 1/f = 298.257223563). The length 40,007.862 km is computed from them.
- Runge's example is his from 1901 (history-of-approximation-theory.com/people/runge); the year isn't quoted in the text.
- Newton-Cotes: the 9-point rule has negative weights: computed.
- Invented: pump, river, car, sales, cost.
- All numbers computed with Python (mpmath) and Octave 8.4. MATLAB not run.

## Chapter 3
- No dates, persons' stories or measured data in the text. Methods, theorems and operation counts (2n^3/3, n^3/3, 8n, 2mn^2) derived or standard textbook knowledge; bounds of Section 3.2 and all proofs are our own write-up.
- Cost of eig: no page opened that states the usual 10 n^3; the table only says "~ n^3, many times LU".
- Not proved, said so in the text: backward stability of pivoting, rate of conjugate gradients, QR algorithm with shifts.
- All numbers: Octave 8.4 and NumPy/SymPy (steps, nonzeros of the Cholesky factor with and without symamd, conditions, fits, eigenvalues). Times are from one computer. A million unknowns by sparse backslash took 2.4 s there, the matrix needs 104 MB. Not run in MATLAB.
- Invented: tanks, pipes, house with three floors, table of singular values, time series 2001 to 2021.

## Chapter 4
- ode23 uses the Bogacki-Shampine pair (2, 3); ode15s uses NDFs, modified BDFs, of orders 1 to 5; BDF2 is A-stable: Shampine and Reichelt, The MATLAB ODE Suite, https://tlakoba.w3.uvm.edu/math6737/paper_Matlab_ode_suite.pdf
- The coefficients of the pair: checked by the order conditions (Problem 1) and by the measured order 3; the page https://en.wikipedia.org/wiki/Bogacki%E2%80%93Shampine_method came without its table.
- Order 5 needs 6 stages: https://www.cs.usask.ca/~spiteri/M314/notes/GST/chapter2.pdf
- No A-stable linear multistep method has an order above 2: G. Dahlquist, A special stability problem for linear multistep methods, BIT 3 (1963) 27-43, Theorem 2.2; read at https://www.math.unipd.it/~alvise/AN_2017/LETTURE/DAHLQUIST_STAB.pdf ; also https://en.wikipedia.org/wiki/Trapezoidal_rule_(differential_equations)
- Invented: the enzyme's rate constants (believable sizes), filament, river, hall.
- Steel slab and string: Volume M9, Chapter 1.
- All numbers: Octave 8.4 and NumPy. Not run in MATLAB.

## Project
- THE BOARD IS INVENTED (powers, k = 15 W/(m K), h = 10 W/(m^2 K), C = 2e6 J/(m^3 K)); the text says so. Believable: 17.4 W/(m K) along a personal computer board with 70 micrometers of copper in all: https://www.electronics-cooling.com/1998/05/conduction-heat-transfer-in-a-printed-circuit-board/ ; air in free convection 2 to 25 W/(m^2 K): see M9-project.md.
- All results: our files in project/ (test_all.m, run_board.m), Octave 8.4. Checked by a second way: 80 C is reached after 296.69 s by eigenvectors of the 960 cells, 296.70 s by bdf2 with 240 steps; rkpair takes 4,573 steps.
- project/ has its own qrfit.m (reflections written out); labs/qrfit.m uses the command qr. Not run in MATLAB.
