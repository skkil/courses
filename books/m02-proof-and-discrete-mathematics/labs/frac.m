function [p, q] = frac(n)
% The fraction p/q at place n = 1, 2, 3, ... of a list of all positive fractions
if n == 1
  p = 1;  q = 1;
else
  [p, q] = frac(floor(n/2));
  if mod(n, 2) == 0, q = p + q; else, p = p + q; end
end
end
