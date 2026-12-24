function [t, Y] = rkpair(f, T, y0, tol, h)
% RKPAIR  y' = f(t, y) from T(1) to T(2) with the pair of orders 3 and 2
% h: first step; tol: bound for the estimated error of one step
t = T(1);  y = y0(:);  Y = y';  k1 = f(t, y);  s = t;
while s < T(2)
  h = min(h, T(2) - s);
  k2 = f(s + h/2, y + h/2*k1);  k3 = f(s + 3*h/4, y + 3*h/4*k2);
  z = y + h*(2*k1 + 3*k2 + 4*k3)/9;  k4 = f(s + h, z);
  E = h*max(abs(-5*k1 + 6*k2 + 8*k3 - 9*k4))/72;
  if E <= tol                             % accept; k4 is the next k1
    s = s + h;  y = z;  k1 = k4;  t(end+1, 1) = s;  Y(end+1, :) = y';
  end
  h = h*min(5, max(0.2, 0.9*(tol/(E + realmin))^(1/3)));
end
end
