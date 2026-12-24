function [x, e] = broot(f, df, a, b, m, tol)
% BROOT  root of f in [a, b], where |f'| >= m > 0 there
left = f(a);
if left*f(b) > 0
  error('f has the same sign at a and b')
end
x = (a + b)/2;  n = 0;
while abs(f(x)) > m*tol && n < 100
  if f(x)*left > 0
    a = x;                             % the root lies to the right
  else
    b = x;
  end
  x = x - f(x)/df(x);  n = n + 1;      % Newton step
  if x <= a || x >= b
    x = (a + b)/2;                     % it left the interval: halve instead
  end
end
e = (abs(f(x)) + 1e-14)/m;             % f is computed right to 1e-14
end
