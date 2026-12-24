% test_all.m  one test for each routine: exact answers and measured orders
kepler = @(x) x - 0.5*sin(x) - 1;
[r, k] = saferoot(kepler, 0, 3, 1e-12);
fprintf('saferoot:  Kepler error %.0e with %d values', abs(r - 1.498701133518), k)
r = saferoot(@(x) (x - 1)^3, 0, 3, 1e-9);
fprintf(', triple root error %.0e\n', abs(r - 1))
s = linspace(0, 3, 1001);
for n = [10 20 40 80]
  x = linspace(0, 3, n + 1);
  e(n) = max(abs(cubspline(x, cos(x), s, [0 -sin(3)]) - cos(s)));
end
fprintf('cubspline: orders'),  fprintf(' %.2f', log2(e([10 20 40])./e([20 40 80])))
F = {@(x) sqrt(x), @(x) 1./(1 + 25*x.^2), @(x) exp(x), @(x) abs(x - 0.3)};
I = [2/3, atan(5)/5, exp(1) - 1, 0.29];
fprintf('\nadapt:     errors/tol')
for j = 1:4,  fprintf(' %.0e', abs(adapt(F{j}, 0, 1, 1e-8) - I(j))/1e-8),  end
for n = [20 40 80]                                  % made solution for the board
  [A, b, u] = made(n);  [v, res] = cgsolve(A, b, 1e-12);
  e(n) = max(abs(v - u));  k(n) = numel(res);
end
fprintf('\ncgsolve:   orders'),  fprintf(' %.2f', log2(e([20 40])./e([40 80])))
fprintf(', steps'),  fprintf(' %d', k([20 40 80]))
t = (0:49)'/49;  B = t.^(0:12);
[x, res, rk, c] = qrfit(B, B*ones(13, 1));
[x2, res, rk2] = qrfit([B(:, 1:4), B(:, 1) + B(:, 2)], cos(t));
fprintf('\nqrfit:     error %.0e, condition %.0e, ranks %d %d', max(abs(x - 1)), c, rk, rk2)
f = @(t, y) -50*(y - cos(t)) - sin(t);  J = @(t, y) -50;      % y = cos(t)
for n = [20 40 80 160],  [t, Y] = bdf2(f, J, [0 2], 1, n);  e(n) = abs(Y(end) - cos(2));  end
fprintf('\nbdf2:      orders'),  fprintf(' %.2f', log2(e([20 40 80])./e([40 80 160])))
g = @(t, y) -2*t*y^2;  G = @(t, y) -4*t*y;
for n = [20 40 80 160],  [t, Y] = bdf2(g, G, [0 2], 1, n);  e(n) = abs(Y(end) - 0.2);  end
fprintf(' and'),  fprintf(' %.2f', log2(e([20 40 80])./e([40 80 160]))),  fprintf('\n')
