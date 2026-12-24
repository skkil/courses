function [s, m] = cubspline(x, y, t, d)
% CUBSPLINE  cubic spline through (x(i), y(i)), values s at the points t
% d = [slope at x(1), slope at x(end)]; without d the ends are straight (natural)
% m holds the second derivatives at the nodes; x must increase
x = x(:);  y = y(:);  n = numel(x);  h = diff(x);  p = diff(y)./h;
A = sparse(n, n);  r = zeros(n, 1);
A(1, 1) = 1;  A(n, n) = 1;                          % natural: m = 0 at both ends
if nargin > 3
  A(1, 1:2) = h(1)*[2 1];         r(1) = 6*(p(1) - d(1));
  A(n, n-1:n) = h(n-1)*[1 2];     r(n) = 6*(d(2) - p(n-1));
end
for i = 2:n-1
  A(i, i-1:i+1) = [h(i-1), 2*(h(i-1) + h(i)), h(i)];
  r(i) = 6*(p(i) - p(i-1));
end
m = A\r;  s = zeros(size(t));
for k = 1:numel(t)
  i = min(max(sum(x <= t(k)), 1), n - 1);           % the piece that holds t(k)
  u = x(i+1) - t(k);  v = t(k) - x(i);  g = h(i);
  s(k) = (m(i)*u^3 + m(i+1)*v^3)/(6*g) + (y(i)/g - m(i)*g/6)*u + (y(i+1)/g - m(i+1)*g/6)*v;
end
end
