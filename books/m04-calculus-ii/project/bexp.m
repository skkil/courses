function [y, e] = bexp(x)
% BEXP  exponential function and a bound e for its error
r = x;  m = 0;
while abs(r) > 0.5                     % now x = 2^m*r
  r = r/2;  m = m + 1;
end
y = 1;  term = 1;
for k = 1:14                           % Taylor polynomial of degree 14
  term = term*r/k;  y = y + term;
end
d = 1e-16 + 20*eps;                    % relative error: remainder, rounding
for j = 1:m
  y = y*y;  d = 2*d + d^2 + eps;       % squaring doubles it
end
e = d*y/(1 - d);
end
