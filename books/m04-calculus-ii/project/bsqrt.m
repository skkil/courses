function [y, e] = bsqrt(a)
% BSQRT  square root of a >= 0 and a bound e for its error
if a == 0,  y = 0;  e = 0;  return,  end
y = (a + 1)/2;                         % never below the root
while y - a/y > 1e-14*y
  y = (y + a/y)/2;                     % Newton's method for y^2 = a
end
e = abs(y - a/y) + 2*eps*y;            % the root lies between a/y and y
end
