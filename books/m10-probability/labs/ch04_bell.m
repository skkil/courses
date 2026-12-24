rng(1)
% 1. the unit ball in 10 dimensions, by random points of the cube [-1, 1]^10
f = @(x) 1024*(sum(x.^2, 2) < 1);
[v, se] = mc(f, @(n) 2*rand(n, 10) - 1, 1e6);
fprintf('ball: %.3f +- %.3f   exact %.3f\n\n', v, se, pi^5/120)

% 2. averages of n numbers: the range that holds the middle half of 4,000 averages
law = {@(n) rand(n, 4000), @(n) -log(rand(n, 4000)), @(n) tan(pi*rand(n, 4000))};
fprintf('    n   uniform  exponential  Cauchy\n')
for n = [1 100 10000]
  w = zeros(1, 3);
  for k = 1:3
    s = zeros(1, 4000);
    for j = 1:max(1, n/100)              % at most 100 rows at a time
      x = law{k}(min(n, 100));  s = s + sum(x, 1);
    end
    a = sort(s/n);  w(k) = a(3000) - a(1000);
  end
  fprintf('%5d  %8.4f  %8.4f  %9.4f\n', n, w)
end
