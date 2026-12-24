% Chapter 2, Problem 22: a t test after 10, 20, ..., 100 values, H0 is true
rng(1);  x = randn(100, 40000);
for level = [0.05 0.010 0.005]
  hit = false(1, 40000);
  for n = 10:10:100
    y = x(1:n, :);  t = mean(y)./(std(y)/sqrt(n));
    hit = hit | 2*tprob(-abs(t), n - 1) < level;
  end
  fprintf('level of each look %.3f, false alarm in %.3f\n', level, mean(hit))
end
