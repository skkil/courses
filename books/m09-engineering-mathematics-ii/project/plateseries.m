function T = plateseries(r, th, n)
% PLATESERIES  the same by the Fourier series, up to the term with r^n
T = 30*ones(size(r));
for k = 1:2:n
  T = T + 100/(pi*k)*r.^k.*sin(k*th);
end
end
