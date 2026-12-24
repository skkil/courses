function r = modpow(a, k, n)
% r = a^k mod n, 0 <= r < n
r = mod(1, n);  a = mod(a, n);
while k > 0
  if mod(k, 2) == 1
    r = mod(r*a, n);
  end
  a = mod(a*a, n);  k = floor(k/2);
end
end
