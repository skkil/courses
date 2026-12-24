function [w0, z, y, M] = vibrate(m, c, k, y0, v0)
% VIBRATE  m*y'' + c*y' + k*y = 0 from y(0) = y0, y'(0) = v0
% w0: natural frequency, z: damping ratio, y(t): free motion, M(w): the factor M
w0 = sqrt(k/m);  z = c/(2*sqrt(m*k));
s = w0*sqrt(z^2 - 1);                       % imaginary if the body swings
if s == 0,  S = @(t) t;  else  S = @(t) sinh(s*t)/s;  end
y = @(t) real(exp(-z*w0*t).*(y0*cosh(s*t) + (v0 + z*w0*y0)*S(t)));
M = @(w) 1./abs(1 - (w/w0).^2 + 2i*z*w/w0);
end
