function [c, est] = chebfit(f, a, b, n)
% CHEBFIT  coefficients c(1), ..., c(n+1) of T_0, ..., T_n for f on [a, b]
% from n + 1 Chebyshev points; est is an error estimate
k = (0:n)';  th = (2*k + 1)*pi/(2*n + 2);
y = f((a + b)/2 + (b - a)/2*cos(th));               % f must accept lists
c = 2/(n + 1)*cos(k*th')*y(:);  c(1) = c(1)/2;
est = max(abs(c(end-1:end)));
end
