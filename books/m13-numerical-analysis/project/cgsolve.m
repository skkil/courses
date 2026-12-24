function [x, res] = cgsolve(A, b, tol)
% CGSOLVE  conjugate gradients for a symmetric positive definite A
% stops at |b - A*x| <= tol*|b|; res holds |b - A*x|/|b| after each step
x = zeros(size(b));  r = b;  p = r;  rr = r'*r;  res = [];
while sqrt(rr) > tol*norm(b) && numel(res) < 10*numel(b)
  q = A*p;  alpha = rr/(p'*q);           % best step along p
  x = x + alpha*p;  r = r - alpha*q;
  new = r'*r;  p = r + new/rr*p;         % next direction, A-orthogonal to p
  rr = new;  res(end+1) = sqrt(rr)/norm(b);
end
end
