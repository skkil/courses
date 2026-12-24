function [t, Y, k] = bdf2(f, J, T, y0, n)
% BDF2  n equal steps of (3*y2 - 4*y1 + y0)/2 = h*f(t2, y2) for y' = f(t, y)
% J(t, y) is the Jacobian matrix (full or sparse); the first step is backward Euler
% one row of Y per time; k is the largest number of Newton steps in one time step
h = (T(2) - T(1))/n;  t = T(1) + h*(0:n)';  y = y0(:);  old = y;  k = 0;
Y = zeros(n + 1, numel(y));  Y(1, :) = y';  I = speye(numel(y));
for i = 1:n
  if i == 1,  a = 1;    r = y;                  % a*y2 - h*f(t2, y2) = r
  else,       a = 3/2;  r = 2*y - old/2;  end
  old = y;
  for j = 1:20
    s = -(a*I - h*J(t(i+1), y))\(a*y - h*f(t(i+1), y) - r);
    y = y + s;
    if norm(s) <= 1e-10*(1 + norm(y)),  break,  end
  end
  k = max(k, j);  Y(i + 1, :) = y';
end
end
