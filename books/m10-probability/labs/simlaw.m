function x = simlaw(Finv, n)
% n random numbers with the distribution function whose inverse is Finv, checked
x = Finv(rand(n, 1));
e = Finv(((1:1e5)' - 0.5)/1e5);                 % 100,000 equal steps
fprintf('mean %.4f (%.4f), variance %.4f (%.4f)\n', mean(x), mean(e), ...
  mean((x - mean(x)).^2), mean((e - mean(e)).^2))
for q = [0.1 0.5 0.9]
  fprintf('share below %8.4f is %.4f (%.1f)\n', Finv(q), mean(x <= Finv(q)), q)
end
