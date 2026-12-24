% makedata.m  How we made fieldmap.txt and lift.txt. Running it writes new files with new noise.
% Look here only after you have found the answers.
addpath('../labs');  randn('seed', 4);  mu0 = 1.25664e-6;
d = [15 20 25 30 40 50 60 70]';                          % mm, end of the coil to the phone
I = 1.28 - 0.012*(0:7)' ;                                % the cell gets tired
Bz = 1e6*coil((d + 9 + 15)/1000, 150, 1, 4.7e-3, 0.030, 0.5e-3);    % per ampere
E = -21.4;
p = E + 0.97*Bz.*I + 0.3*randn(8, 1);  m = E - 0.97*Bz.*I + 0.3*randn(8, 1);
f = fopen('fieldmap.txt', 'w');  fprintf(f, '%4.0f %6.2f %8.1f %8.1f\n', [d I p m]');  fclose(f);
k = (0:4)';  x = 150e-3/1200 + 2*0.16e-3 + 2*k*0.10e-3;  % steel, dirt and k sheets of paper
B = 0.90*mu0*300*0.93./x;                                % a tenth of the flux misses the bar
F = 2*B.^2*pi*0.004^2/(2*mu0).*(1 + 0.04*randn(5, 1));
f = fopen('lift.txt', 'w');  fprintf(f, '%d %6.2f\n', [k round(F/9.81/0.02)*0.02]');  fclose(f);
