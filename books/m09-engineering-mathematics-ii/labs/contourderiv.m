function d = contourderiv(f, a, n, r, N)
% CONTOURDERIV  n-th derivative of f at a, from N points of a circle, radius r
if nargin < 5, N = 64; end
u = exp(2i*pi*(0:N-1)/N);
d = factorial(n)/r^n*mean(f(a + r*u)./u.^n);
end
