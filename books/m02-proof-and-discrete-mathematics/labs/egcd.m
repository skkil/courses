function [g, x, y] = egcd(a, b)
% g = gcd(a,b) = a*x + b*y
if b == 0
  g = a;  x = 1;  y = 0;
else
  [g, s, t] = egcd(b, mod(a, b));
  x = t;  y = s - floor(a/b)*t;
end
end
