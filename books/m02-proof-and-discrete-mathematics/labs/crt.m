function x = crt(a, m, b, n)
% x = a mod m, x = b mod n, 0 <= x < m*n
a = mod(a, m);  d = mod(b - a, n);
x = a + m*mod(d*modinv(m, n), n);
end
