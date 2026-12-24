# Sources of Volume M8, Engineering Mathematics I - Transforms

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- Molybdenum-99 half-life 66 h, technetium-99m about 6 h, daily washing out possible (as often as every 6 h): https://en.wikipedia.org/wiki/Technetium-99m_generator . That many hospitals do it once a day is general knowledge, not read in this source.
- A type of defibrillator with a damped sine wave from a capacitor, a coil and the patient; preferred ranges 25 to 500 microfarad and 25 to 500 mH, examples 45 to 180 microfarad and 250 mH: https://patents.google.com/patent/US5899924 . The values in Example 1.5 (40 microfarad, 100 mH, 2,000 V, 50 ohm) are chosen round numbers, not data of a device.
- All other settings (plate, motor, valve, crane, thermometer, lamps, rain, earthquake) are invented. All numbers were recomputed (sympy, Python, Octave 8.4). Not run in MATLAB.

## Chapter 2
- No outside facts. All settings (antenna, tablet, sensor, motor, loan, store, bridge signal, museum) are invented, and the text gives no source for them.
- All numbers were recomputed (sympy, Python, Octave 8.4). Not run in MATLAB. sound(y, fs) is described from the manual and wasn't tried with a loudspeaker.

## Chapter 3
- Bowed string: slow build-up and sudden release of the force at the bridge, a "saw tooth" signal; the body has many resonances and shapes the strengths of the harmonics: https://www.phys.unsw.edu.au/music/people/The-Violin2.pdf
- Lowest string of a violin G3 = 196 Hz, A4 = 440 Hz: https://hyperphysics.gsu.edu/hbase/Music/violin.html
- A sharp above A4: 440*(2^(1/12) - 1) = 26.2 Hz, equal temperament, calculated.
- Mathematics is standard. All numbers recomputed (Python/SciPy, Octave 8.4). Not run in MATLAB. sound was called without an audio device, so nobody has listened to the result yet.
- Typical or invented: heart signal with main parts below 40 Hz, notch with ratio 0.1, motor, power supply, loudspeaker, microphone, spark, weather service, laser pulse of 100 fs at 800 nm.

## Chapter 4
- Hearing 20 Hz to 20 kHz, CD 44,100 samples a second, room for the filter between 20 and 22.05 kHz: https://en.wikipedia.org/wiki/44.1_kHz
- FFT: Cooley and Tukey 1965; Gauss's method in a treatise written about October 1805 and printed in 1866: Heideman, Johnson, Burrus, https://www.cis.rit.edu/class/simg716/Gauss_History_FFT.pdf
- Film with about 24 pictures a second, wheels that seem to turn backward: https://www.livescience.com/32406-what-makes-wheels-appear-to-spin-backward.html
- Tide periods 12.42 h (Moon) and 12.00 h (Sun): https://faculty.washington.edu/luanne/pages/ocean420/notes/TidesIntro.pdf
- All numbers recomputed (Python/SciPy, Octave 8.4). Not run in MATLAB. No own whistle was recorded; the lab uses a made-up tone.
- Invented: wheel, bicycle, stroboscope, motor and gear, guitar strings, cathedral, tuner readings.

## Chapter 5
- Greenhill, 1881, column that buckles under its own weight, constant from the first zero of a Bessel function: https://en.wikipedia.org/wiki/Self-buckling ; also in the search result list https://eng.libretexts.org/Bookshelves/Mechanical_Engineering/Structural_Mechanics_(Wierzbicki)/09%3A_Advanced_Topic_in_Column_Buckling/9.01%3A_The_Tallest_Column (not read). The constant 7.837 is our own calculation (series and matrix, Octave and Python).
- Steel E = 200 GPa and 7,850 kg/m^3: usual handbook values, used as given numbers.
- Given numbers without a source ("take"): plastic ruler, spaghetti, tree, fuel block, copper bar. Invented data: loads and displacements in Problem 9.
- Zeros of J_0, tan z = z, Airy ratio: computed with SciPy and Octave 8.4.

## Project
- The tune, its strengths and lengths are ours (maketune.m makes them). No recording is used.
- Tone numbers (69 = A4 = 440 Hz, 12 equal half tones): standard tuning, also used in labs/p11_tuner.m of the kit.
- All results: our files in project/, Octave 8.4, 20 trials with noise for each level in answer (f). Not run in MATLAB. audioread tried with a stereo wav file at 44,100 Hz that we wrote from the tune (eight notes right), not with a phone recording.
