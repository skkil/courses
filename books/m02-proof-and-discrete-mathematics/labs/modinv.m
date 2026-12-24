function x = modinv(a, n)
% a*x = 1 mod n, 0 <= x < n
[g, x] = egcd(mod(a, n), n);
if g ~= 1
  error('no inverse, gcd is %d', g)
end
x = mod(x, n);
end
