function [lo, up, gap] = sumbounds(f, a, b, n)
% Lower and upper sum with n equal pieces. f must be monotone on [a, b].
h = (b - a)/n;  y = f(a + (0:n)*h);
s = [sum(y(1:n)), sum(y(2:n+1))]*h;      % left sum, right sum
lo = min(s);  up = max(s);  gap = up - lo;
end
