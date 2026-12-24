function [x, res, rk, c] = qrfit(A, b)
% QRFIT  least squares by reflections with column exchange
% x solution, res = |b - A*x|, rk rank, c estimate of the condition of A
[Q, R, p] = qr(A, 0);                    % A(:, p) = Q*R, |R(k, k)| falls
d = abs(diag(R));  rk = sum(d > max(size(A))*eps*d(1));
y = Q'*b;  x = zeros(size(A, 2), 1);
x(p(1:rk)) = R(1:rk, 1:rk)\y(1:rk);      % the other unknowns stay 0
res = norm(b - A*x);  c = d(1)/d(end);
end
