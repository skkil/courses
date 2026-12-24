function [Q, half, verdict] = formaxes(A)
% FORMAXES  axes, half axes and type of x'*A*x = 1 for a symmetric matrix A
[Q, D] = eig((A + A')/2);                % the columns of Q are the axes
d = diag(D)';  tol = 1e-12*max(abs(d));  % smaller than tol counts as 0
half = 1./sqrt(max(d, 0));               % Inf: this axis misses the curve
if all(d > tol),           verdict = 'bowl, stable';
elseif all(d >= -tol),     verdict = 'trough, neutral';
elseif any(d > tol),       verdict = 'saddle, unstable';
else,                      verdict = 'upside down, unstable';
end
end
