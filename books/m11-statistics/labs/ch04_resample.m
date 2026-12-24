rng(1)
% 1. sleep data: all 1024 sign changes of the differences
d = [1.2 2.4 1.3 1.3 0 1.0 1.8 0.8 4.6 1.4];
S = 2*(dec2bin(0:1023) - '0') - 1;               % each row: ten signs
fprintf('sign changes: p = %.4f\n', mean(abs(S*d') >= sum(d) - 1e-9))
% 2. the bootstrap for a median, and for a maximum
x = [21 24 25 27 28 29 31 33 34 36 39 42 47 58 190]';
[se, ci] = boot(x, @median, 4000);
fprintf('median 33, SE %.1f, interval %g to %g\n', se, ci)
u = rand(20, 1);  [~, ~, t] = boot(u, @max, 4000);
fprintf('resamples with the same maximum: %.3f\n', mean(t == max(u)))
% 3. a coin, flip by flip (1 = success), with a flat prior
flips = [1 1 0 1 1 1 0 1 0 1];  g = 0.0005:0.001:1;
for n = [1 3 10]
  k = sum(flips(1:n));
  r = gridpost(@(p) k*log(p) + (n-k)*log(1-p), @(p) 0*p, g);
  fprintf('%2d flips: mean %.3f, interval %.3f to %.3f\n', n, r.mean, r.ci)
end
% 4. the same posterior from a random walk
f = @(p) (p > 0 & p < 1).*p.^7.*(1 - p).^3;       % known up to a factor
N = 100000;  p = zeros(1, N);  p(1) = 0.5;
for i = 2:N
  new = p(i-1) + 0.3*randn;
  if rand < f(new)/f(p(i-1)), p(i) = new; else, p(i) = p(i-1); end
end
b = mean(reshape(p, 1000, 100));                  % averages of 100 blocks
fprintf('Metropolis: mean %.4f +- %.4f\n', mean(b), 1.96*std(b)/10)
