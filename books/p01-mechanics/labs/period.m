function [T, a, b] = period(U, m, E, x0, d)
% PERIOD  turning points a < x0 < b and period T for the energy E > U(x0)
% U: function of x (also of an array), d: a step shorter than any hill is wide
a = x0;  while U(a) < E,  a = a - d;  end   % walk to the left until U >= E
b = x0;  while U(b) < E,  b = b + d;  end
a = fzero(@(x) U(x) - E, [a, a + d]);
b = fzero(@(x) U(x) - E, [b - d, b]);
n = 2000;  s = ((1:n) - 0.5)*pi/n - pi/2;   % midpoints, never at the ends
x = (a + b)/2 + (b - a)/2*sin(s);           % so dx = (b - a)/2*cos(s) ds
T = 2*sum((b - a)/2*cos(s)./sqrt(2/m*(E - U(x))))*pi/n;
end
