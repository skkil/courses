function [x, res, rk, c] = qrfit(A, b)
% QRFIT  least squares by our own reflections, with column exchange
% x solution, res = |b - A*x|, rk rank, c estimate of the condition of A
[m, n] = size(A);  p = 1:n;  b = b(:);  R = A;  y = b;
for k = 1:min(m, n)
  [s, j] = max(sum(R(k:m, k:n).^2, 1));  j = j + k - 1;   % largest rest first
  R(:, [k j]) = R(:, [j k]);  p([k j]) = p([j k]);
  v = R(k:m, k);  a = norm(v);
  if a == 0,  break,  end
  v(1) = v(1) + (2*(v(1) >= 0) - 1)*a;  v = v/norm(v);
  R(k:m, k:n) = R(k:m, k:n) - 2*v*(v'*R(k:m, k:n));
  y(k:m) = y(k:m) - 2*v*(v'*y(k:m));
end
d = abs(diag(R));  rk = sum(d > max(m, n)*eps*d(1));
x = zeros(n, 1);  x(p(1:rk)) = triu(R(1:rk, 1:rk))\y(1:rk);
res = norm(b - A*x);  c = d(1)/d(end);
end
