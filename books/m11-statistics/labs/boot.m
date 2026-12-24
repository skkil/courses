function [se, ci, t] = boot(x, stat, B)
% Bootstrap: B resamples of the rows of x. Standard error of stat(x),
% 95% percentile interval, and all B values, sorted.
  n = size(x, 1);  t = zeros(B, 1);
  for b = 1:B
    t(b) = stat(x(randi(n, n, 1), :));    % n rows, drawn with replacement
  end
  se = std(t);  t = sort(t);
  ci = [t(ceil(0.025*B)), t(ceil(0.975*B))];
end
