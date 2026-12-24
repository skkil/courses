function [b, n] = saferoot(f, a, b, tol)
% SAFEROOT  a root of f between a and b, at most tol away (and rounding)
% f(a) and f(b) need different signs; n counts the values of f
fa = f(a);  fb = f(b);  n = 2;  c = a;  fc = fa;  w = abs(b - a);
if sign(fa)*sign(fb) > 0,  error('same sign at both ends'),  end
while true
  if sign(fb) == sign(fc),  c = a;  fc = fa;  end   % the root is between b and c
  if abs(fc) < abs(fb)                              % let b be the better end
    a = b;  b = c;  c = a;  fa = fb;  fb = fc;  fc = fa;
  end
  m = (c - b)/2;  t = tol/2 + eps*abs(b);
  if abs(m) <= t || fb == 0,  break,  end
  s = fb*(b - a)/(fa - fb);                         % the secant step
  slow = mod(n, 3) == 0 && abs(m) > w/4;            % not halved by 3 steps?
  if mod(n, 3) == 0,  w = (2 - slow)*abs(m);  end
  if ~(s/m > 0 && s/m < 1) || slow,  s = m;  end    % then halve the bracket
  if abs(s) < t,  s = sign(m)*t;  end               % never a smaller step
  a = b;  fa = fb;  b = b + s;  fb = f(b);  n = n + 1;
end
end
