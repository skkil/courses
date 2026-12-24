function t = tquant(p, nu)
% the p-quantile of the t law with nu degrees of freedom, 0 < p < 1
% p and nu: numbers, or lists of the same size
  t = zeros(size(p + nu));  p = p + 0*t;  nu = nu + 0*t;
  for i = 1:numel(t)
    q = min(p(i), 1 - p(i));                       % solve in the left half
    u = fzero(@(u) tprob(tan(u), nu(i)) - q, [-pi/2 0]);
    t(i) = sign(p(i) - 0.5)*tan(-u);               % t = tan(u) is never too large
  end
end
