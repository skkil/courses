function [t, Y] = odefix(f, T, y0, n, p)
% ODEFIX  n equal steps for y' = f(t, y) from T(1) to T(2), y a column
% order p = 1: Euler, 2: midpoint, 4: Runge-Kutta; one row of Y per time
h = (T(2) - T(1))/n;  t = T(1) + h*(0:n)';  y = y0(:);
Y = zeros(n + 1, numel(y));  Y(1, :) = y';
for i = 1:n
  s = f(t(i), y);                              % the slope k1
  if p > 1,  k2 = f(t(i) + h/2, y + h/2*s);  end
  if p == 2,  s = k2;  end
  if p == 4
    k3 = f(t(i) + h/2, y + h/2*k2);  k4 = f(t(i) + h, y + h*k3);
    s = (s + 2*k2 + 2*k3 + k4)/6;
  end
  y = y + h*s;  Y(i + 1, :) = y';
end
end
