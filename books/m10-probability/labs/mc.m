function [est, se, ci] = mc(f, sampler, n)
% Monte Carlo estimate of the mean of f(X) from n random points.
% sampler(n) returns n values of X, one in each row.
  y = f(sampler(n));
  est = mean(y);  se = std(y)/sqrt(n);
  ci = est + [-1.96 1.96]*se;            % holds the mean in 95% of all runs
end
