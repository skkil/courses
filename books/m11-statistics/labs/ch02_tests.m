% 1. exact coverage of two intervals for a share, n = 20
n = 20;  k = (0:n)';  p = 0.005:0.005:0.995;
B = arrayfun(@(j) nchoosek(n, j), k).*p.^k.*(1 - p).^(n - k);   % binomial laws
s = 1.96*sqrt(k.*(n - k)/n)/n;  simple = [k/n - s, k/n + s];
w = wilson(k, n, 0.95);
c1 = sum(B.*(simple(:,1) <= p & p <= simple(:,2)));
c2 = sum(B.*(w(:,1) <= p & p <= w(:,2)));
plot(p, c1, 'k--'), hold on, plot(p, c2, 'b'), hold off
fprintf('p = 0.1: simple %.3f, Wilson %.3f\n', c1(20), c2(20))
fprintf('all p:   simple %.3f, Wilson %.3f on average\n', mean(c1), mean(c2))
% 2. power of the t test for a shift of half a standard deviation
rng(1);  Phi = @(z) erfc(-z/sqrt(2))/2;
fprintf('  n  t test  formula\n')
for n = [10 20 32 34 50]
  x = 0.5 + randn(n, 40000);
  t = mean(x)./(std(x)/sqrt(n));  pv = 2*tprob(-abs(t), n - 1);
  fprintf('%3d   %.3f    %.3f\n', n, mean(pv < 0.05), Phi(0.5*sqrt(n) - 1.96))
end
% 3. 1,000 studies, each with 100 tests of a true null hypothesis
x = randn(10, 100000);  t = mean(x)./(std(x)/sqrt(10));
P = reshape(2*tprob(-abs(t), 9), 100, 1000);
fprintf('some false alarm: %.3f, with Bonferroni %.3f\n', ...
  mean(any(P < 0.05)), mean(any(P < 0.05/100)))
