function [a, r, c] = linrec(p, q, a0, a1, N)
% a_n = p*a_(n-1) + q*a_(n-2) with q not 0
a = [a0, a1, zeros(1, N-1)];                  % the terms a_0 to a_N
for k = 3:N+1,  a(k) = p*a(k-1) + q*a(k-2);  end
D = p^2 + 4*q;  r = [p + sqrt(D), p - sqrt(D)]/2;     % the two roots
if D == 0
  c = [a0, a1/r(1) - a0];                     % a_n = (c1 + c2*n)*r1^n
else
  B = (a1 - r(1)*a0)/(r(2) - r(1));  c = [a0 - B, B]; % a_n = c1*r1^n + c2*r2^n
end
end
