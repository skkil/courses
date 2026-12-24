function [C, N, R, p] = bases(A)
% Bases of the column space, null space and row space from one elimination
[R, p] = reduce(A);  n = size(A, 2);  r = numel(p);
free = setdiff(1:n, p);                  % all columns without a pivot
C = A(:, p);                             % pivot columns of A, not of R
N = zeros(n, n - r);  N(free, :) = eye(n - r);  N(p, :) = -R(1:r, free);
R = R(1:r, :);                           % now A = C*R
end
