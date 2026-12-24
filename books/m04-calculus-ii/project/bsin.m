function [y, e] = bsin(x)
% BSIN  sine and a bound e for its error
k = round(x/pi);  r = x - k*pi;        % abs(r) <= pi/2
y = 0;  term = r;
for j = 1:10                           % powers 1, 3, ..., 19
  y = y + term;
  term = -term*r^2/((2*j)*(2*j + 1));
end
e = abs(term) + 4*eps*(abs(x) + 3);    % term is now r^21/21!
y = y*(1 - 2*mod(k, 2));
end
