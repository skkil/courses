function [p, H, y] = machine(b, a, w, t)
% MACHINE  for H = b(s)/a(s): the poles, H(iw) and the step response y(t)
p = roots(a);  H = polyval(b, 1i*w)./polyval(a, 1i*w);
[r, q] = residue(b, [a 0]);  y = 0*t;       % split H(s)/s
for k = 1:numel(r)
  m = sum(abs(q(1:k-1) - q(k)) < 1e-3);     % did this pole come before?
  y = y + r(k)*t.^m/factorial(m).*exp(q(k)*t);
end
y = real(y);
end
