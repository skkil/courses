function [x, res] = cubic(f)
% CUBIC  the three roots of f(1) x^3 + f(2) x^2 + f(3) x + f(4)
f = f/f(1);  s = f(2)/3;                 % x = y - s removes the square term
p = 3*s^2 - f(3);  q = -polyval(f, -s);  % now y^3 = p y + q
r = sqrt(q^2/4 - p^3/27);
t = q/2 + r;                             % this is u^3
if abs(q/2 - r) > abs(t), t = q/2 - r; end
u = t^(1/3);  v = 0;
if u ~= 0, v = p/(3*u); end
w = (-1 + 1i*sqrt(3))/2;
x = [u + v; w*u + w^2*v; w^2*u + w*v] - s;
res = abs(polyval(f, x));                % 0 for exact roots
