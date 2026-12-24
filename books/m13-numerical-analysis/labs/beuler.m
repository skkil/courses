function [t, Y] = beuler(f, J, T, y0, n)
% BEULER  n equal steps of backward Euler with Newton's method inside
% J(t, y) is the Jacobian matrix of f with respect to y
h = (T(2) - T(1))/n;  t = T(1) + h*(0:n)';  y = y0(:);
Y = zeros(n + 1, numel(y));  Y(1, :) = y';
for i = 1:n
  old = y;
  for k = 1:20                            % solve y - h*f(t, y) = old
    d = (eye(numel(y)) - h*J(t(i+1), y))\(y - h*f(t(i+1), y) - old);
    y = y - d;
    if norm(d) <= 1e-12*(1 + norm(y)),  break,  end
  end
  Y(i + 1, :) = y';
end
end
