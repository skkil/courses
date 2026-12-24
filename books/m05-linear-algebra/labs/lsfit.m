function [x, r, rel, share] = lsfit(A, b)
% LSFIT  least squares for A*x = b by QR; r = b - A*x, rel = |r|/|b|
% share(k): the part of column k that the columns before it can't give
[Q, R] = qr(A, 0);
share = abs(diag(R))'./sqrt(sum(A.^2, 1));
if min(share) < 1e-8
  [s, k] = min(share);
  warning('lsfit: column %d almost depends on the ones before it', k)
end
x = R\(Q'*b);  r = b - A*x;  rel = norm(r)/norm(b);
end
