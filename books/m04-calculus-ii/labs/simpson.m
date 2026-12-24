function [S, est, bound] = simpson(f, a, b, n, M4)
% Simpson's rule with n panels, n = 4, 8, 12, ...; f must accept lists
if mod(n, 4) ~= 0,  error('n must be a multiple of 4'),  end
rule = @(y, h) h/3*(y(1) + y(end) + 4*sum(y(2:2:end-1)) + 2*sum(y(3:2:end-2)));
h = (b - a)/n;  y = f(linspace(a, b, n + 1));
S = rule(y, h);
est = abs(S - rule(y(1:2:end), 2*h))/15;      % estimate from n/2 panels
bound = NaN;
if nargin == 5,  bound = M4*(b - a)*h^4/180;  end   % proved if |f''''| <= M4
end
