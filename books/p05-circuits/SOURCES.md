# Sources of Volume P5, Circuits

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Light of a filament lamp ~ v^3.4 to v^3.5, current ~ v^0.55: https://en.wikipedia.org/wiki/Lamp_rerating (estimates near the rated voltage; we use it at 76 percent of it and say "roughly")
- Car battery 12.6 V at rest, about 9.6 V while cranking, hundreds of amperes: https://engineerfix.com/how-many-volts-does-it-take-to-start-a-car/ ; 0.020, 0.064 and 2.6 ohm are chosen values of this size
- Speed of light, wavelengths: CODATA 2022
- Platinum 0.385 percent per degree: usual standard value (IEC 60751, linear part), here as a given number
- ngspice: https://ngspice.sourceforge.io/ngspice-tutorial.html (download, Linux packages, Homebrew, batch mode -b); all runs with version 42
- Resistance 2/pi between diagonal neighbors in an endless net: computed with labs/nodesolve.m (0.6367 at 101 x 101) and the known value 2/pi
- Steel 2e-7 ohm m and 0.5 kJ/(kg K), wrench and battery: order of magnitude, for an estimate
- All other values (cells, strip, cable, boat, box, touch screen) are chosen, not measured
- nodesolve.m checked against ngspice 42: 60 random resistor networks with E and G sources, 30 with sines, L, C and an ideal op amp; singular cases and unknown control nodes give an error

## Chapter 2
- Glass pH electrode: 59.16 mV per pH unit at 25 C, 10 to 1,000 Mohm: Texas Instruments AN-1852, https://ti.com/lit/pdf/SNOA529 ; 250 Mohm is a chosen value in this range
- TLC2272, typical values at 5 V and 25 C (gain 35 V/mV with 10 kohm, offset 0.3 mV, input current 1 pA, 4.65 V at 1 mA, gain-bandwidth 2.18 MHz, supply 4.4 to 16 V, 140 ohm): https://www.ti.com/lit/gpn/tlc2272 (electrical table of the data sheet checked a second time, 24 December 2026, by a separate reading of TI's file: all values agree. The 140 ohm there is a closed-loop value at 1 MHz with gain 10; the text gives it without a source, as an assumed R_o)
- Thermocouple 41 uV per degree: usual value for type K near room temperature, here as a given number
- Lemon cell 0.9 V behind 2 kohm, photodiode currents, guitar pickup: chosen values of a usual size, for estimates and exercises
- Readings in labs/ch02_box.txt and in Problem 17 are made up and called so
- ngspice runs: version 42, labs/ch02_amp.cir

## Chapter 3
- Camera flash: one 1.5 V cell charges 100 uF to over 300 V, empties in milliseconds: University of Colorado, https://physicslabs.colorado.edu/demos/electricity-and-magnetism/capacitance/energy-stored-in-a-capacitor/camera-flash/ ; 80 to 240 uF and 180 to 330 V in small cameras: https://en.wikipedia.org/wiki/Photoflash_capacitor . The 3 ohm of the lamp, the 10 kilohm and the five seconds are chosen values of a plausible size.
- Switch bounce: 18 switches tested, 16 of them 1.557 ms on average and 6.2 ms at most (two outliers, 11.3 and 157 ms, left out): Jack Ganssle, A Guide to Debouncing, https://my.eng.utah.edu/~cs5780/debouncing.pdf
- Human body model 100 pF, 1.5 kilohm: https://en.wikipedia.org/wiki/Human-body_model
- Labels with an LC circuit near 8.2 MHz: https://patents.google.com/patent/US5111186
- 1 uH for a meter of wire: rule of thumb, order of magnitude from mu0*l/(2 pi)*(ln(2l/r) - 1)
- Defibrillator, fuel valve, nerve cell, relay, adapter cable, power supply filter and the readings in Problem 20: made up or typical values
- Calculated in Octave 8.4 and ngspice 42: overshoot, snubber with stray capacitance (peak 199.95 V at 0.50 us), all answers

## Chapter 4
- AM stations 10 kHz apart in the Americas, 9 kHz elsewhere: https://en.wikipedia.org/wiki/Channel_spacing
- 530 to 1,700 kHz: https://en.wikipedia.org/wiki/AM_expanded_band and the first edition, Volume 10, Chapter 9 (200 uH, Q about 100)
- 63.9 MHz: proton frequency at 1.5 T, 42.577 MHz/T (CODATA 2022)
- Sound of an AM station about 5 kHz to each side: follows from the spacing of 10 kHz
- The coil, load, loudspeaker, hub dynamo, ultrasound sensor, scanner coil, heart monitor and probe have typical or chosen values
- Calculated in Octave 8.4 with labs/nodesolve.m, phasors.m, bodelines.m and in ngspice 42 (.tran and .ac)

## Project
- TLC2274 (the quad of the TLC2272 of Chapter 2): 4.4 to 16 V supply, 2.2 MHz, about 2 mA, output nearly up to both supplies, offset at most 2.5 mV: Texas Instruments, https://www.ti.com/product/TLC2274 . The limit of 4 V in opamp.lib is our own cautious choice for a 9 V battery.
- The idea of a potentiometer between input and output of an inverting amplifier with its wiper feeding the virtual earth: P. J. Baxandall, Negative-Feedback Tone Control, Wireless World, October 1952, https://effectrode.com/wp-content/uploads/2018/09/negative_feedback_tone_baxandall.pdf (not named in the text)
- The circuit with three branches, its values, parts5.txt (random factors within 5 percent, fixed) and the two recordings of makerec.m are ours. Not built, only calculated (Octave 8.4) and simulated (ngspice 42).
- All numbers: files in project/ (tone, gain, tospice, spread, tones, levels, makerec, compare)
