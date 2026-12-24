function r = oneway(y, g, C)
% Analysis of variance for the groups g, 95% intervals for all pairs (Tukey),
% and for each row of C (weights that add up to 0) a planned contrast
  y = y(:);  [name, ~, g] = unique(g(:));  k = numel(name);
  n = accumarray(g, 1);  m = accumarray(g, y)./n;
  r = lm([ones(numel(y), 1), double(g == 2:k)], y);     % group 1 is the reference
  r.m = m;  r.n = n;  q = tukeyq(0.95, k, r.nu)/sqrt(2);
  fprintf('between %9.4g  df %3d  mean square %9.4g  F = %.3f  p = %.3g\n', ...
    r.F*(k - 1)*r.s^2, k - 1, r.F*r.s^2, r.F, r.pF)
  fprintf('within  %9.4g  df %3d  mean square %9.4g\n', r.rss, r.nu, r.s^2)
  for i = 1:k-1
    for j = i+1:k
      h = q*r.s*sqrt(1/n(i) + 1/n(j));
      fprintf('group %g - group %g: %.4g [%.4g, %.4g]\n', name(j), name(i), ...
        m(j) - m(i), m(j) - m(i) - h, m(j) - m(i) + h)
    end
  end
  if nargin < 3, return, end
  for c = C'
    e = c'*m;  se = r.s*sqrt(sum(c.^2./n));
    fprintf('contrast %.4g, SE %.4g, t = %.2f, p = %.3g\n', e, se, e/se, ...
      2*tprob(-abs(e/se), r.nu))
  end
end
