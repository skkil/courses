% ch06_identities.m  Which of these eight formulas are identities?
d(1) = check(@(x) sin(x + 0.7),     @(x) sin(x) + sin(0.7),        -9, 9);
d(2) = check(@(x) sin(x).^2,        @(x) (1 - cos(2*x))/2,         -9, 9);
d(3) = check(@(x) cos(3*x),         @(x) 4*cos(x).^3 - 3*cos(x),   -9, 9);
d(4) = check(@(x) cos(x/2),         @(x) sqrt((1 + cos(x))/2),     -9, 9);
d(5) = check(@(x) sin(x).*sin(3*x), @(x) (cos(2*x) - cos(4*x))/2,  -9, 9);
d(6) = check(@(x) sin(x).^4 + cos(x).^4, @(x) 1 - sin(2*x).^2,     -9, 9);
d(7) = check(@(x) sin(x).^6 + cos(x).^6, @(x) 1 - 3/4*sin(2*x).^2, -9, 9);
d(8) = check(@(x) asin(sin(x)),     @(x) x,                        -9, 9);
for k = 1:8
  if d(k) < 1e-12
    fprintf('%d  passed\n', k)
  end
end
