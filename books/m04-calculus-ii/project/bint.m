function [y, e] = bint(f, a, b, M4, tol)
% BINT  integral of f from a to b, where |f''''| <= M4; f accepts lists
n = 4;
while (b - a)^5*M4/(180*n^4) > tol/2   % choose the step in advance
  n = 2*n;
end
[y, est, bound] = simpson(f, a, b, n, M4);
top = max(abs(f(linspace(a, b, n + 1))));
e = bound + (n + 8)*eps*(b - a)*top;   % remainder, rounding
end
