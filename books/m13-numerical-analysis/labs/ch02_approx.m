% ch02_approx.m  Points for curves, sines and areas
f = @(x) 1./(1 + 25*x.^2);  t = linspace(-1, 1, 2001);
for n = [10 20]
  x = linspace(-1, 1, n + 1);
  e1 = polyval(polyfit(x, f(x), n), t) - f(t);         % equal spacing
  e2 = chebval(chebfit(f, -1, 1, n), -1, 1, t) - f(t);
  e3 = cubspline(x, f(x), t) - f(t);
  fprintf('n = %d: equal %.3g, Chebyshev %.2g, spline %.2g\n', n, ...
          max(abs(e1)), max(abs(e2)), max(abs(e3)))
end
q = pi/4;  t = linspace(-q, q, 2001);
[c, est] = chebfit(@sin, -q, q, 7);  e = chebval(c, -q, q, t) - sin(t);
fprintf('sine, degree 7: error %.1e, estimate %.1e\n', max(abs(e)), est)
[x, w] = gaussrule(5);
fprintf('five Gauss points: %.1e\n', w'*exp(x) - (exp(1) - exp(-1)))
[I, E, n] = adapt(@sqrt, 0, 1, 1e-8);
fprintf('sqrt: error %.0e, estimate %.0e, %d values\n', abs(I - 2/3), E, n)
g = @(x) 1./((x - 0.3).^2 + 1e-6);  exact = 1000*(atan(700) + atan(300));
[I, E, n] = adapt(g, 0, 1, 1e-8);
fprintf('peak: error %.0e, estimate %.0e, %d values\n', abs(I - exact), E, n)
