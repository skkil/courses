# Sources of Volume P3, Strength of Materials

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Table 1.1 (typical values, rounded): D. Roylance, Mechanics of Materials, Appendix 7.1 on LibreTexts, https://eng.libretexts.org/Bookshelves/Mechanical_Engineering/Mechanics_of_Materials_(Roylance)/07:_Appendices/7.01:_Material_Properties (strong steel 4340, glass, concrete, bone, spruce strength, nylon, expansion coefficients), and Strength Book, Appendix C, https://engineeringmechanicsoer.github.io/StrengthBook/Appendix%20C.html (steel A-36: 200 GPa, 250 and 400 MPa, 12e-6; aluminum 6061-T6: 68.9 GPa, 26 GPa, 255 and 290 MPa, 24e-6; concrete 11e-6, pressed 30 MPa). Softwood E = 11 GPa and 420 kg/m^3: strength data for C24, https://www.taylormaxwell.co.uk/uploads/files/Strength-data-C16-C24-TR26.pdf (10.8 GPa, 420 kg/m^3).
  Chosen between the sources: steel G = 77, nu = 0.30 (sources 75 to 76 and 0.29 to 0.32, so that G = E/(2(1+nu))); strong steel E = 205, G = 80, alpha 12 (Roylance 210, 76, 14; AZoM on AISI 4340, https://azom.com/article.aspx?ArticleID=6772: E 190 to 210, G 80, alpha 12.3, 7.85 g/cm^3; so within its range); concrete E = 30 (sources 22 to 48); nylon G = 1 (source 0.76).
- Hole in a strip, K = 2 + (1 - d/w)^3 on the net section, within about 2 percent up to d/w = 0.7 (Heywood's fit to Howland's values): https://www.polyu.edu.hk/aae/AAEVirtualLab/modules/fatigue-crack-growth/stress-concentration.html
- The two curves of Figure 1.2 are drawn from these numbers (steel: ends of plateau 1.6 percent, greatest stress at 18, break at 27 percent are chosen; aluminum: Ramberg-Osgood with exponent 28.7), not measured.
- Hair: strength about 200 to 260 MPa, https://physicsworld.com/a/thin-hairs-beat-thicker-ones-in-strength-test ; diameter 60 to 80 micrometers, https://bionumbers.hms.harvard.edu/bionumber.aspx?id=114258 ; about 100,000 on a head, https://healthline.com/health/how-many-hairs-on-a-human-head
- Load on the hip in jogging about 550 percent of the body weight, one patient with an instrumented implant (Bergmann and others 1993): https://pubmed.ncbi.nlm.nih.gov/8349721/ (abstract read). The earlier text said four times in running, which is too low.
- Modulus of real wire rope 13.4 million psi = 92 GPa: https://stacks.cdc.gov/view/cdc/10304/cdc_10304_DS1.pdf
- Assumed, and worded as such: size of the thigh bone (Problem 10), 10 GPa for concrete that creeps (Problem 11).
- Made up, and said so in the text: labs/ch01_line.txt. All other numbers in examples and problems are invented.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB. The FreeCAD line of the lab was not tried.

## Chapter 2
- labs/ipe.txt: sizes of the 18 European beams IPE 80 to IPE 600, https://www.wermac.org/steel/dim_ipe_inp.html. Masses from https://www.britishsteel.co.uk/wp-content/uploads/2026/07/IPE-datasheet-21.07.26.pdf (IPE 100 to 600) and https://blog.projectmaterials.com/quick-answers/steel/ipe-beam-dimensions-weight/ (IPE 80); the masses on wermac.org are about 2 percent higher and don't fit 7,850 kg/m^3. S of IPE 270 in the maker's table: 429 cm^3. The labs leave out the round corners between web and flange, so I and S come out a few percent below the values of the makers' tables.
- Allowed stresses of softwood, 7.5 MPa in bending and 0.71 MPa in shear (C24): https://www.taylormaxwell.co.uk/uploads/files/Strength-data-C16-C24-TR26.pdf
- Bars for concrete, 500 MPa (B500A, B, C): https://concretecentre.com/Codes/European-standards-for-reinforcement.aspx
- Material data: Table 1.1 (sources of Chapter 1).
- Skis, wind turbine blades and aircraft floors as sandwich structures: common knowledge, not looked up. Density of foam 60 kg/m^3, wind pressure 500 N/m^2, brick 1,900 kg/m^3, E = 40 GPa of fiberglass: typical values, assumed.
- The balcony, the pier, all loads and all other sizes are invented.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Chapter 3
- "Tests on metal tubes scatter around both rules, on average a little closer to von Mises": swh.princeton.edu/~maelabs/mae324/07/07mae_15.htm ("The von Mises yield model is in better agreement with the data than the Tresca model") and D. Roylance, MIT 3.11 module on yield (ocw.mit.edu, "a somewhat better fit"). The scatter: T. Wierzbicki, Structural Mechanics, section 11.9 "Experimental Validation" (eng.libretexts.org), which collects tension, compression and torsion tests on thin tubes and says "there is no clear winner between the two competing theories".
- E, G, nu of steel (200 GPa, 0.3) and aluminum (70 GPa, 0.33): usual rounded values (table in Chapter 1). Friction angle of sand 30 to 40 degrees, unit weights 17 (dry), 18 and 20 to 20.5 kN/m^3 (saturated): usual rounded textbook values. Concrete about ten times stronger in compression than in tension: usual rule of thumb.
- Drink can (r = 33 mm, t = 0.10 mm, 0.35 MPa): sizes from the plan, not looked up in print; the text states them as the data of the example. labs/ch03_can.txt is made up (p = 0.35 MPa, rosette 5 degrees off, small fixed errors), and the text says so.
- Invented: chalk with 0.20 N m, bridge girder readings, drive shaft, retaining wall, all problem data (sign post, ship shaft, pipeline, gas bottle, tanks with 500 and 1,500 MPa allowed stress).
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB. The chalk test was not carried out by us.

## Chapter 4
- Limits for the sag, L/300 to L/500 (instantaneous, beam on two supports): EN 1995-1-1, Table 7.2, as quoted on roymech.org/Related/Construction/Timber.html.
- Measured buckling loads of thin round shells lie between 10 % and 90 % of the classical value: "Probing the stability landscape of cylindrical shells for buckling knockdown factors", ncbi.nlm.nih.gov/pmc/articles/PMC9922549. The value of 2.7 kN for the can uses the classical 0.605 E t/r (E = 70 GPa).
- Plate buckling factors C = 3.6 and 0.4 come from k pi^2/(12 (1 - nu^2)) with k = 4 and 0.43, nu = 0.3 (standard values; derived in P50).
- E of wood 11 GPa and wood strength about 50 MPa: table in Chapter 1. Crushing of the meter stick at about 40 MPa: usual rounded value.
- Rail (A = 7,670 mm^2, I = 5.12e6 mm^4) are the usual catalog values of a 60 kg/m rail from memory; two pages searched didn't show them, so the text gives them as data of the problem without a name.
- Tree: 10 GPa and 800 kg/m^3 for green wood are rounded assumptions; 54 m is Greenhill's formula h^3 = 7.84 E r^2/(4 rho g), checked by script. Measured trees reach on average about a quarter of the limit: T. McMahon, Size and Shape in Biology, Science 1973 (sccs.swarthmore.edu copy), line through the middle of the data at one-fourth of the critical height.
- Invented: labs/ch04_straw.txt (made up from column.m with E I = 19,900 N mm^2, 20 MPa, bow 0.4 mm and errors of 2 to 3 %; the text says so), Southwell data of Problem 17 (P_cr = 2,200 N, a = 1.8 mm), frequencies of Problem 23, all other beams and columns.
- All numbers recomputed with Octave 8.4 and Python; brace stiffness 16 pi^2 EI/L^3 also checked with a finite difference eigenvalue calculation. Not run in MATLAB. Ruler and straws were not tested by us.

## Project
- No outside data. Stick size 114 x 10 x 2 mm and E about 11 to 12 GPa are our assumptions for craft sticks (usual rounded values; two pages searched gave no measured data). The text tells the reader to measure.
- Mass of a stick 1.4 g: 114 x 10 x 2 mm at about 620 kg/m^3.
- simbridge.m is a made-up bridge with fixed hidden faults: thickness, E and bow of 46 sticks from fixed sine tables, share of load 53/47, effective length factor 0.85, glued joints that tear at 390 N; test sticks and glued pairs from fixed tables. No random numbers.
- All numbers in the text and the answers come from project/predict.m and breakit.m in Octave 8.4. The wooden bridge was not built, no stick was pressed by us, and FreeCAD wasn't tried; the text says so.
- Files: bridge.m, simbridge.m, predict.m, breakit.m (use labs/truss.m and labs/column.m).
