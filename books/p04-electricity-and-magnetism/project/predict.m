% predict.m  Field of one coil (150 turns, no steel) for 1 A, before you measure
addpath('../labs')
z = [30 40 60 80 100]/1000;  B = coil(z, 150, 1, 4.5e-3, 0.030, 0.5e-3);
p = 0.55e-3;  k = 0:149;  r = 4.5e-3 + (floor(k/54) + 0.5)*p;  m = sum(pi*r.^2);
fprintf('%4.0f mm: %6.2f microtesla, dipole formula %.2f times this\n', ...
  [1000*z; 1e6*B; 2e-7*m./z.^3./B])
