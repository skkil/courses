function [y, e] = batan(x)
% BATAN  arctangent of x and a bound e for its error
if x < 0
  [y, e] = batan(-x);  y = -y;
elseif x > 1
  [y, e] = batan(1/x);  y = pi/2 - y;  e = e + 3*eps;
elseif x > 0.42                        % half the angle
  [y, e] = batan(x/(1 + bsqrt(1 + x^2)));  y = 2*y;  e = 2*e + 3*eps;
else
  y = 0;  p = x;
  for j = 1:2:39
    y = y + p/j;  p = -p*x^2;
  end
  e = abs(p)/41 + 6*eps*x;             % alternating series
end
end
