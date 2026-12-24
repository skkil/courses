function [p, H, h] = digital(b, a, th, n)
% DIGITAL  the same for a recurrence with the coefficients b, a (as in filter)
% poles in z, H at the angles th per step, first n values of the pulse response
p = roots(a);  v = exp(-1i*th);
H = polyval(b(end:-1:1), v)./polyval(a(end:-1:1), v);
h = filter(b, a, [1 zeros(1, n-1)]);
end
