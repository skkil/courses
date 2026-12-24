# Sources of Volume P2, Statics

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- No measured outside data. The door, crane, ladder, winch, forklift, table and tree are invented with believable sizes. ch01_ruler.txt is made up and called so in the text.
- g = 9.81 m/s^2. Drag law as in Volume P1, Chapter 1; C_d of about 0.3 for a tree crown is an assumption for an estimate to a power of ten.
- All numbers recomputed with Python (numpy) and Octave 8.4.

## Chapter 2
- No measured outside data. Jib, derrick, stool, bolt cutter, truck crane, roof, bridge, dump truck, brake and toggle clamp are invented with believable sizes. 80 kN per meter for a heavy train and 100 N/mm^2 for steel are round values for an estimate.
- Maxwell's theorem on trusses and the hexagon of critical form: standard results, derived here.
- All numbers recomputed with Python (numpy) and with labs/truss.m in Octave 8.4.

## Chapter 3
- No measured or historical facts are printed. Water 1,000 kg/m^3, steel 7,850 kg/m^3, concrete 2,400 kg/m^3 are usual rounded values.
- Drag coefficient of a tree crown in a storm (about 0.3, crown gives way) in Problem 18 is an assumed value for an estimate.
- Invented: loading platform, dam wall, hatch, steel angle 80 x 60 x 10 (sharp corners, so it differs a little from a rolled one), power lines, slackline, ropeway, wing, all loads. labs/ch03_chain.txt is made up (catenary with a = 0.2756 m, span 1.20 m, length 2.40 m, errors about 2 to 3 mm), and the text says so.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Chapter 4
- ISO metric threads: M20 pitch 2.5 mm, basic pitch diameter 18.376 mm; M12 pitch 1.75 mm, 10.863 mm (upper limits of 6h): https://amesweb.info/Screws/metric-thread-chart.aspx (read December 2026). Mean radii 9.19 and 5.43 mm in the text. Real flanks: 30 degrees, factor 1/cos 30 = 1.155 on mu.
- Rolling resistance: car tires on concrete 0.010 to 0.015, measured car tires 0.0062 to 0.0150, passenger rail car about 0.0020: https://en.wikipedia.org/wiki/Rolling_resistance (read December 2026). The text says about 0.01 and 0.002.
- Gasoline about 34 MJ per liter of heat, a quarter at the wheels (Problem 18): given in the problem as rough values.
- The endless chain on a triangular block (Problem 20) is an old argument (Stevin, 1586). The text prints no name and no date.
- Friction coefficients 0.15 to 0.6, loads, tower, dump truck, belts: assumed, typical values. labs/ch04_rope.txt is made up (mu = 0.21, load 4.9 N, errors 5 percent), and the text says so.
- All numbers recomputed with Python and Octave 8.4. Not run in MATLAB.

## Project
- No outside data. All sizes and masses are our plan. simcrane.m is a made-up crane with fixed hidden errors (lengths, anchors, scale factor 1.03 and offset 0.03 kg, string stiffness 3,000 N, small fixed reading errors, no random numbers).
- All numbers in the text and the answers come from project/predict.m, measure.m and gap.m in Octave 8.4. The wooden crane was not built and FreeCAD wasn't tried out by us; the text says so for both.
- Files: crane.m, tipload.m, place.m, simcrane.m, predict.m, measure.m, gap.m (use labs/truss.m)
