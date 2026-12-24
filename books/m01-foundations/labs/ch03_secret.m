% ch03_secret.m  Share a secret among five guards
p = [5 -8 42];                         % 5x^2 - 8x + 42, the secret is p(0) = 42
x = [1 2 3 4 5];
y = polyval(p, x);                     % one share for each guard
fprintf('shares: %d %d %d %d %d\n', y)

k = [1 2 3];  a = polyfit(x(k), y(k), 2);  fprintf('%d %d %d find %.9f\n', k, a(3))
k = [1 3 5];  a = polyfit(x(k), y(k), 2);  fprintf('%d %d %d find %.9f\n', k, a(3))
k = [2 4 5];  a = polyfit(x(k), y(k), 2);  fprintf('%d %d %d find %.9f\n', k, a(3))

for_two = @(s) polyfit([0 x(1) x(2)], [s y(1) y(2)], 2);   % guards 1 and 2 guess s
a = for_two(0);   fprintf('secret  0: %.1f x^2 + (%.1f) x\n', a(1), a(2))
a = for_two(42);  fprintf('secret 42: %.1f x^2 + (%.1f) x + 42\n', a(1), a(2))
a = for_two(99);  fprintf('secret 99: %.1f x^2 + (%.1f) x + 99\n', a(1), a(2))
