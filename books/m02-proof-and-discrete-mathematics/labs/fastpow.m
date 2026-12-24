function [y, c] = fastpow(x, n)
% y = x^n for a whole number n >= 1, and c counts the multiplications
if n == 1
  y = x;  c = 0;
elseif mod(n, 2) == 0
  [h, c] = fastpow(x, n/2);
  y = h*h;  c = c + 1;
else
  [h, c] = fastpow(x, n - 1);
  y = h*x;  c = c + 1;
end
end
