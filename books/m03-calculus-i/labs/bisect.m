function [a, b, n] = bisect(f, a, b, tol)
% BISECT  a root of f in [a, b]
if f(a)*f(b) > 0
  error('same sign at both ends')
end
n = 0;
while b - a > tol
  m = (a + b)/2;  n = n + 1;
  if f(a)*f(m) <= 0, b = m;
  else, a = m; end
end
end
