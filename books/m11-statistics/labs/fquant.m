function f = fquant(p, a, b)
% the p-quantile of the F law with a (top) and b (bottom) degrees of freedom
  f = zeros(size(p));
  for i = 1:numel(p)
    f(i) = tan(fzero(@(u) fprob(tan(u), a, b) - p(i), [0 pi/2]));
  end
end
