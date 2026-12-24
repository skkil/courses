function [y, e] = blog(a)
% BLOG  natural logarithm of a > 0 and a bound e for its error
k = 0;
while a > 4/3                          % a = 2^k*c with 2/3 <= c <= 4/3
  a = a/2;  k = k + 1;
end
while a < 2/3
  a = 2*a;  k = k - 1;
end
y = k*series(1/3) + series((a - 1)/(a + 1));
e = 1e-17*(abs(k) + 1) + 8*eps*(abs(k) + 1);
end

function s = series(z)                 % ln((1 + z)/(1 - z)), abs(z) <= 1/3
s = 0;  p = 2*z;
for j = 1:2:33
  s = s + p/j;  p = p*z^2;
end
end
