% choose.m  Which wire, how many turns?  Bad case: 0.3 mm, 500.  Good: 0.1 mm, 2000
addpath('../labs')
for d = [0.4 0.5 0.6]*1e-3
  for N = [100 200 300 400 600]
    [m1, I, dT, R] = design(N, d, 0.3e-3, 500);  m2 = design(N, d, 0.1e-3, 2000);
    fprintf('%.1f mm, %3d turns: %.2f ohm, %.2f A, %3.0f At, %4.2f to %4.1f kg, +%2.0f K\n', ...
      1e3*d, N, R, I, N*I, m1, m2, dT)
  end
end
