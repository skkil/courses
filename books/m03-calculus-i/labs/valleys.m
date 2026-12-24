function [x, y] = valleys(f, a, b, n)
% VALLEYS  local minima of f inside [a, b], as far as n steps show them
t = linspace(a, b, n + 1);
s = sign(diff(f(t)));                    % -1 falls, +1 rises, step by step
inner = t(2:end-1);
low = inner(s(1:end-1) < 0 & s(2:end) >= 0);
h = (b - a)/n;
x = [];  y = [];
for c = low                              % search on both sides of each low point
  [x(end+1), y(end+1)] = fminbnd(f, c - h, c + h, optimset('TolX', 1e-8));
end
end
