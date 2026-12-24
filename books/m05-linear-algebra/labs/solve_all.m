function [x, N, r] = solve_all(A, b)
% All solutions of A*x = b: x plus any combination of the columns of N.
% x is [] if there is no solution, and r is the rank of A.
n = size(A, 2);  [R, p] = reduce([A b]);
none = any(p == n + 1);                   % a row that says 0 = 1
p = p(p <= n);  r = numel(p);  free = setdiff(1:n, p);
x = zeros(n, 1);  x(p) = R(1:r, n + 1);   % the free unknowns are 0
N = zeros(n, n - r);  N(free, :) = eye(n - r);  N(p, :) = -R(1:r, free);
if none, x = []; end
end
