function [A, b, u] = made(n)
% MADE  test for the equations of the board: n x n cells on the unit square,
% -(u_xx + u_yy) + u = f, insulated edges, made for u = p(x)*p(y), p = 3*x^2 - 2*x^3
x = ((1:n)' - 0.5)/n;  p = 3*x.^2 - 2*x.^3;  pp = 6 - 12*x;  e = ones(n, 1);
B = spdiags([-e, [1; 2*ones(n-2, 1); 1], -e], -1:1, n, n);
A = kron(speye(n), B) + kron(B, speye(n)) + speye(n^2)/n^2;
u = kron(p, p);  b = (u - kron(p, pp) - kron(pp, p))/n^2;
end
