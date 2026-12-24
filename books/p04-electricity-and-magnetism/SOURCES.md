# Sources of Volume P4, Electricity and Magnetism

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Constants e, eps0, k, m_e, m_p, G, k_B: CODATA 2022, NIST, as in books/SOURCES.md, Volume 10
- Exponent of Coulomb's law, Williams, Faller and Hill, 1971, (2.7 +- 3.1)e-16: https://contemporary-physicslab.github.io/Demolab/main/book/5%20EM/5A%20electrostatics/5A20%20Coulombs%20Law/5A2001%20Coulombs%20Law/5A2001.html (the article itself, doi 10.1103/PhysRevLett.26.721, not read)
- Fine-weather field of about 100 V/m, pointing down; field under a thunderstorm up to 10,000 V/m or more: https://arxiv.org/pdf/astro-ph/0702432 and https://books.nap.edu/read/898/chapter/61
- Air breaks down near 3e6 V/m; copper coin (63.55 g/mol, 29 electrons); water dipole moment 6.2e-30 C m; uranium nucleus; lightning and cars (US National Weather Service: metal body, not the tires): books/SOURCES.md, Volume 10
- Ion engine: exhaust up to 90,000 mph = 40 km/s, https://www.nasa.gov/wp-content/uploads/2015/08/ionpropfact_sheet_ps-01628.pdf ; mass of xenon 131.29 u; gap and field are typical values chosen so that the speed fits. Chemical rockets: RS-25, hydrogen and oxygen, 452.3 s in vacuum = 4.44 km/s, https://l3harris.com/sites/default/files/2024-07/l3harris-ar-rs-25-spec-sheet.pdf
- Distance of the first water molecules around a sodium ion: Na-O 0.238 nm, 5 to 6 molecules, https://www.osti.gov/pages/servlets/purl/1389653 (read December 2026). The energy with a point dipole is a rough model
- Factor e^(2 pi) behind a mesh: from Laplace's equation, exp(-2 pi z/a) is the slowest term
- All data in problems without a source here are invented. The field lines in Figures 1.1 and 1.2 were calculated (image charges, equal flux per line)

## Chapter 2
- Constants: CODATA 2022, NIST, as in books/SOURCES.md, Volume 10
- Copper: 8.5e28 free electrons per m^3, 1.68e-8 ohm m, 0.0039 per degree, 1,600 km/s; tungsten 0.0045 per degree; sea water 0.21 ohm m; signal speed on cables 50 to 99 percent of c; permittivities and breakdown fields in the table; cell membrane (1 uF/cm^2, 70 mV, 4 nm); fission, about 200 MeV; nuclear radius 1.25 A^(1/3) fm; breakdown of air: books/SOURCES.md, Volume 10
- Defibrillator: 100 uF, 1,683 V at 150 J, patients of 75 to 80 ohm in https://www.documents.philips.com/doclib/enc/fetch/577774/577795/SMART_Biphasic_Application_Note_(ENG)_2.pdf ; our 150 uF, 1,600 V and 75 ohm are chosen values of this size
- Fields of 100 kV/m inside thunderclouds: https://arxiv.org/pdf/astro-ph/0702432
- Gasoline 32 MJ per liter; a frog held in a magnetic field: books/SOURCES.md, Volume 10
- Figure 2.3 (rod with a tip of 5 mm radius, 2 cm above a plate, 10 kV) from Volume 10, checked again with charges on the axis and their images: 20.7 kV/cm at the tip, 2.25 kV/cm at the plate, equipotentials within 0.05 kV
- Polypropylene 1e14 to 1e16 ohm m (listed as 1e16 to 1e18 ohm cm), eps_r 2.2 to 2.6; polyethylene 22 to 27 kV/mm (we use 20): https://www.professionalplastics.com/professionalplastics/content/downloads/ElectricalPropertiesofPlastics.pdf
- Glass 1e9 to 1e13 ohm m: https://hyperphysics.gsu.edu/hbase/Tables/rstiv.html ; soils 50 to 500 ohm m: https://engineeringtoolbox.com/amp/soil-resistivity-d_1865.html
- Ball of 1 mm radius: corona ends near 74 kV/cm at 100 kPa and 50 Hz, so about 7 kV, and the field falls with the radius: https://pmc.ncbi.nlm.nih.gov/articles/PMC8915065
- Battery readings and foil capacitor readings are made up and called so

## Chapter 3
- Constants (mu_0, e, u, electron and proton mass): CODATA 2022, NIST, https://physics.nist.gov/cuu/Constants/
- Masses of neon-20 and neon-22 (19.9924 u, 21.9914 u): NIST, https://www.physics.nist.gov/cgi-bin/Compositions/stand_alone.pl?ele=Ne
- Neon-20 and neon-22, Thomson and Aston, Cambridge, 1913: NNDC Discovery of Nuclides, https://www.nndc.bnl.gov/discovery/abstracts/10/22.pdf ; first isotopes of an element that isn't radioactive: Wikipedia, Isotope, and SOURCES.md of the first edition, Volume 10
- Oersted, April 1820, published July 1820: APS News, https://aps.org/apsnews/2008/07/1820-oersted-electromagnetism ; Biot and Savart 1820: first edition, Volume 10
- Hall, 1879: https://en.wikipedia.org/wiki/Edwin_Hall
- Field of the Earth 30 to 60 microtesla, core about half the Earth's radius: https://en.wikipedia.org/wiki/Geomagnetic
- Susceptibilities (water, copper, aluminum, oxygen) and permeabilities (99.8 percent iron at most 5,000, quenched steel 50 to 100): https://hyperphysics.gsu.edu/hbase/tables/magprop.html ; https://en.wikipedia.org/wiki/Permeability_(electromagnetism)
- Saturation of iron alloys 1.6 to 2.2 T: https://en.wikipedia.org/wiki/Magnetic_saturation
- Carriers in copper 8.5e28 per cubic meter, magnetization of strong magnets near 1e6 A/m, scanner fields of 1.5 T: checked for the first edition, Volume 10
- The phone readings (ch03_phone.txt), the Hall table of Problem 12 and all values in problems are made up or typical.
- Hall sensors in phone compasses (one maker with 95 percent of the market in 2010): https://spectrum.ieee.org/a-compass-in-every-smartphone

## Chapter 4
- Constants (mu_0, epsilon_0, c): CODATA 2022, NIST, https://physics.nist.gov/cuu/Constants/
- Faraday, 1831: APS News, https://www.aps.org/apsnews/2001/08/faraday-electromagnetism
- Maxwell's letter to Faraday of 19 October 1861 with 193,088 and 193,118 miles per second: https://epsilon.ac.uk/view/faraday/letters/Faraday4081 ; the same year's paper: https://en.wikipedia.org/wiki/On_Physical_Lines_of_Force
- Hertz, waves of about 4 m from 1886 on, transverse, with the speed of light: https://en.wikipedia.org/wiki/Heinrich_Hertz and first edition, Volume 10
- Charging pads near 140 kHz: https://en.wikipedia.org/wiki/Qi_(standard)
- Solar constant 1,361 W/m^2: Kopp and Lean 2011, https://espo.nasa.gov/node/30086
- Field of the electron in hydrogen 5.1e11 V/m: calculated, e/(4 pi eps0 a0^2)
- Heat of vaporization of helium, about 2.6 kJ per liter: 20.6 J/g, 125 g/L, 2.56 kJ/L, University of Stuttgart, https://www.pi1.uni-stuttgart.de/institute/links-internal-information/cryo-fluids/
- GM of the Sun and the astronomical unit: Volume P1, Chapter 4
- The readings of the falling magnet (ch04_drop.txt), the bicycle generator, the brake, the car motor, the defibrillator (typical size) and the laser are made up or typical values. The magnet in the pipe is the calculated case of the first edition, Volume 10.

## Project
- Internal resistance of a fresh AA cell, 0.15 to 0.3 ohm: Energizer E91 data sheet, https://data.energizer.com/pdfs/E91_Max_NA.pdf
- Enameled wire stands at least 155 degrees C, so the limit of 60 degrees C is for tape, paper and fingers: https://elektrisola.com/Products/Enamelled-Wire/Types
- Saturation of steel 1.6 to 2.2 T: https://en.wikipedia.org/wiki/Magnetic_saturation ; permeability of steel between about 100 and some thousands: https://en.wikipedia.org/wiki/Permeability_(electromagnetism)
- Copper, 8.96 g/cm^3 and 0.385 J/(g K): https://www.knowledgedoor.com/2/elements_handbook/copper.html ; resistivity 1.72e-8 ohm m is the standard for annealed copper wire (the purest metal has 1.68e-8)
- 10 W per square meter and kelvin: free convection in gases 2 to 25, radiation near room temperature 4 to 5: ASHRAE Handbook, https://handbook.ashrae.org/Handbooks/F21/SI/F21_Ch04/F21_Ch04_si.aspx ; the text says 'about'
- fieldmap.txt and lift.txt are made up with project/makedata.m. The coil was not wound, and the text says so.
- phyphox (RWTH Aachen University) is named as a tool, no file of it is included.
