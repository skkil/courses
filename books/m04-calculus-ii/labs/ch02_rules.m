% ch02_rules.m  Errors of the trapezoid rule and of Simpson's rule
trap = @(f, n) (sum(f(linspace(0, 1, n + 1))) - (f(0) + f(1))/2)/n;   % on [0, 1]
f = @(x) exp(-x.^2);  I = sqrt(pi)/2*erf(1);       % exact values I and 2/3
for n = [32 64 128]
  e = [trap(f, n) - I, simpson(f, 0, 1, n) - I];
  d = [trap(@sqrt, n) - 2/3, simpson(@sqrt, 0, 1, n) - 2/3];
  fprintf('%4d %9.1e %9.1e %9.1e %9.1e\n', n, e, d)
end
[S, est, bound] = simpson(f, 0, 3, 24, 12);
fprintf('area to 3: %.6f, estimate %.1e, bound %.1e\n', S, est, bound)
