# Sources of Volume M2, Proof and Discrete Mathematics

The text, problems, figures and code were written for this book. These are the outside facts and data it uses and where they were checked, chapter by chapter.

## Chapter 1
- n^2+n+41 is Euler's: https://mathworld.wolfram.com/Prime-GeneratingPolynomial.html (first failure at n = 40 recomputed)
- Goldbach's claim "odd number = prime + twice a square", counterexample 5777: https://en.wikipedia.org/wiki/Stern_prime (first failure 5777 recomputed)
- Smallest solution of m^2 - 61 n^2 = 1: m = 1766319049, n = 226153980: https://en.wikipedia.org/wiki/Pell%27s_equation (identity recomputed exactly; that it is the smallest is taken from the page)
- Completeness and incompleteness theorem: only pointed to (Volume M25).
- Invented: contract, order files, blood test, pallets, warranty, servers. The battery formula is standard circuit theory. All other numbers recomputed.

## Chapter 2
- Diagonal argument published by Cantor in 1891: https://en.wikipedia.org/wiki/Cantor%27s_diagonal_argument
- Continuum hypothesis: Goedel 1938, Cohen 1963, if the axioms are consistent: https://plato.stanford.edu/entries/continuum-hypothesis/
- The list of all positive fractions in the lab is the tree of N. Calkin and H. Wilf (Recounting the rationals, 2000): https://en.wikipedia.org/wiki/Calkin%E2%80%93Wilf_tree (found by search, not named in the text; our Problem 25 proves it; first 5000 places checked by program)
- Tower of Hanoi: Edouard Lucas, 1883: https://en.wikipedia.org/wiki/Tower_of_Hanoi
- Collatz: unproved, checked by computer up to 2^71; 27 needs 111 steps, highest value 9232 (recomputed): https://en.wikipedia.org/wiki/Collatz_conjecture
- Gray code in rotary encoders: https://en.wikipedia.org/wiki/Gray_code
- File permissions read 4, write 2, execute 1: common Unix convention, no page read.
- Invented: laptops, batteries, archive, processor, thermometer.

## Chapter 3
- 94 graphic ASCII characters without the space (52 letters, 10 digits, so 32 others): https://oeis.org/wiki/ASCII
- NIST forbids composition rules ("Verifiers and CSPs SHALL NOT impose other composition rules", sec. 3.1.1.2) and asks for length: https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-63B-4.pdf ; reasons: https://pages.nist.gov/800-63-4/sp800-63b/passwords
- Binary Golay code, 2^12 words of 23 bits, corrects 3 errors, perfect (Problem 8): https://en.wikipedia.org/wiki/Binary_Golay_code
- US coins 1, 5, 10, 25, 50 cents and euro coins 1, 2, 5, 10, 20, 50 cents, 1 and 2 euros: common knowledge. Counts 292 and 73,682 computed.
- Merge sort with at most N log2(N) comparisons, 44,100 samples a second for sound: textbook knowledge, no page read.
- Invented: chips, tasks, slots, links, savings, cable, bread, form. All numbers computed (Octave, Python).

## Chapter 4
- EAN-13 check digit, weights 1 and 3: https://gs1.org/how-calculate-check-digit-manually . The code 4012345678901 in the text is invented.
- Check digits mod 97 with remainder 1 (ISO/IEC 7064 MOD 97-10, used by IBAN): https://en.wikipedia.org/wiki/International_Bank_Account_Number . The bill number is invented.
- Sunzi Suanjing, remainders 2, 3, 2 by 3, 5, 7: https://enwp.org/Chinese_remainder_theorem
- Leap year rule, 97 leap days in 400 years: https://aa.usno.navy.mil/faq/leap_years . Weekdays checked with Python's calendar.
- Secret sharing with remainders mod a prime (Problem 8): see M1-ch01.md, Shamir 1979. The shares are invented.
- That no fast way to factor large numbers is known (answer 21): common knowledge, no page read.
- Invented: dials, packets, hash table, letter code.

## Chapter 5
- Euler's paper on the bridges of Konigsberg: presented to the St. Petersburg Academy on 26 August 1735, published 1741; land masses with 5, 3, 3, 3 bridges: en.wikipedia.org/wiki/Seven_Bridges_of_K%C3%B6nigsberg
- Caffeine C8H10N4O2: NIST Chemistry WebBook, webbook.nist.gov/cgi/cbook.cgi?ID=58-08-2 (structure from the InChI there: two fused rings, four double bonds)
- Football with 12 pentagons and 20 hexagons, 60 corners, 90 edges, C60 of the same shape: en.wikipedia.org/wiki/Truncated_icosahedron
- Binary sequences in which every window occurs once, used for reading absolute positions: US patent 5442147 (Position-sensing apparatus), en.wikipedia.org/wiki/De_Bruijn_sequence
- Four color theorem, Appel and Haken 1976, computer checked: en.wikipedia.org/wiki/Four_color_theorem
- Lean (project, "Going further"): open-source proof assistant with a small trusted kernel and the library Mathlib (more than a million lines): lean-lang.org
- Other data (streets, villages, exams, meetings, radio stations) are invented and computed.
- All sources were looked up for the longer edition (sources/M2-ch08.md); nothing new was added.
