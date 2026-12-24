function F = ftnum(f, a, b, w)
% FTNUM  integral of f(t)*exp(-i*w*t) over [a, b] for each number in w
% Fourier coefficients of a period T:  c = ftnum(f, 0, T, 2*pi/T*n)/T
t = linspace(a, b, 40001);  h = t(2) - t(1);
y = f(t);  y([1 end]) = y([1 end])/2;          % the trapezoid rule
F = zeros(size(w));
for k = 1:numel(w),  F(k) = h*sum(y.*exp(-1i*w(k)*t));  end
end
