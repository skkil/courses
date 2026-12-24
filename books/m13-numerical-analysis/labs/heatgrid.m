function [x, u] = heatgrid(a, f, u0, T, n, m, th)
% HEATGRID  u_t = a*u_xx + f(x, t) for 0 < x < 1, u = 0 at both ends
% n cells, m steps to T; th = 0 explicit, 1 backward Euler, 1/2 Crank-Nicolson
x = (0:n)'/n;  i = 2:n;  u = u0(x);  u([1 end]) = 0;  dt = T/m;  r = a*dt*n^2;
e = ones(n - 1, 1);  I = speye(n - 1);
A = r*spdiags([e -2*e e], -1:1, n - 1, n - 1);
for k = 1:m
  s = (1 - th)*f(x(i), (k - 1)*dt) + th*f(x(i), k*dt);
  u(i) = (I - th*A)\((I + (1 - th)*A)*u(i) + dt*s);
end
end
