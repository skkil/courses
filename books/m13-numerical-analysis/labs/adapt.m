function [I, E, n] = adapt(f, a, b, tol, y)
% ADAPT  integral of f from a to b by Simpson's rule, halving where needed
% E is the estimated error, n counts the values of f
c = (a + b)/2;  n = 2;
if nargin < 5,  y = [f(a) f(c) f(b)];  n = 5;  end
u = f((a + c)/2);  v = f((c + b)/2);
S1 = (b - a)/6*(y(1) + 4*y(2) + y(3));              % one parabola
S2 = (b - a)/12*(y(1) + 4*u + 2*y(2) + 4*v + y(3)); % two
E = abs(S2 - S1)/15;  I = S2 + (S2 - S1)/15;
if E > tol && abs(b - a) > 1e-14*(abs(a) + abs(b))
  [I1, E1, n1] = adapt(f, a, c, tol/2, [y(1) u y(2)]);
  [I2, E2, n2] = adapt(f, c, b, tol/2, [y(2) v y(3)]);
  I = I1 + I2;  E = E1 + E2;  n = n + n1 + n2;
end
end
