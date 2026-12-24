% ch04_fermat.m  Remainders at work, and composites that look prime
[g, x, y] = egcd(43, 17);  fprintf('%d = 43*(%d) + 17*(%d)\n', g, x, y)
fprintf('inverse of 17 mod 43: %d\n', modinv(17, 43))
fprintf('7^1000000 mod 1000 = %d\n', modpow(7, 1e6, 1000))
x = crt(2, 3, 3, 5);  fprintf('%d, then %d\n', x, crt(x, 15, 2, 7))
list = [];
for n = 3:9999
  if ~isprime(n) && modpow(2, n - 1, n) == 1
    list = [list n];
  end
end
fprintf('%d composites pass:\n', numel(list))
fprintf('%5d %5d %5d %5d %5d %5d %5d %5d\n', list),  fprintf('\n')
