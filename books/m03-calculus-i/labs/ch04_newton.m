% ch04_newton.m  Newton's method: fast near a root, hard to predict far away
[r, s] = newton(@(x) cos(x) - x, @(x) -sin(x) - 1, 1);
for k = 1:length(s)
  fprintf('%d  %.15f  error %.1e\n', k - 1, s(k), abs(s(k) - r))
end
g = @(x) x^3 - x;  dg = @(x) 3*x^2 - 1;          % the roots are -1, 0 and 1
for x0 = [0.44 0.45 0.46 0.47 0.50 0.60]
  fprintf('%.2f to %2.0f   ', x0, newton(g, dg, x0) + 0)      % + 0 turns -0 into 0
end
fprintf('\n')
