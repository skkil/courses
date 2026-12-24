% ch04_steps.m  A stiff reaction, and a heat equation that explodes
k = [1000 100 100];  e0 = 0.001;               % 1/(mM s), 1/s, 1/s, mM
F = @(t, y) [-k(1)*(e0 - y(2))*y(1) + k(2)*y(2); ...
              k(1)*(e0 - y(2))*y(1) - (k(2) + k(3))*y(2)];
J = @(t, y) [-k(1)*(e0 - y(2)),  k(1)*y(1) + k(2); ...
              k(1)*(e0 - y(2)), -k(1)*y(1) - k(2) - k(3)];
for tol = [1e-3 1e-5 1e-7]
  [t, Y] = rkpair(F, [0 10], [1; 0], tol, 1e-4);
  fprintf('pair, tol %.0e: %4d steps, s(10) = %.6f\n', tol, numel(t) - 1, Y(end, 1))
end
for n = [50 100 200]
  [t, Y] = beuler(F, J, [0 10], [1; 0], n);
  fprintf('backward Euler: %4d steps, s(10) = %.6f\n', n, Y(end, 1))
end
zero = @(x, t) 0*x;  spike = @(x) double(abs(x - 0.5) < 1e-9);
for r = [0.50 0.51]                            % 20 cells, 200 steps, a = 1
  [x, u] = heatgrid(1, zero, spike, 200*r/400, 20, 200, 0);
  [x, v] = heatgrid(1, zero, spike, 200*r/400, 20, 200, 1);
  fprintf('r = %.2f: explicit %.4f, implicit %.4f\n', r, max(abs(u)), max(abs(v)))
end
f = @(x, t) (pi^2 - 1)*exp(-t)*sin(pi*x);      % made for u = exp(-t)*sin(pi*x)
for n = [10 20 40]
  [x, u] = heatgrid(1, f, @(x) sin(pi*x), 1, n, n, 1/2);
  fprintf('%2d cells: error %.2e\n', n, max(abs(u - exp(-1)*sin(pi*x))))
end
