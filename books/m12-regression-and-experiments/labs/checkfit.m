function checkfit(X, y)
% Four pictures of the residuals, and a list of the rows to look at
  r = lm(X, y);  n = numel(r.fit);  p = n - r.nu;
  h = r.h;  one = h > 1 - 1e-9;  h(one) = NaN;    % rows that fit themselves
  z = r.res./(r.s*sqrt(1 - h));                     % standardized
  t = z.*sqrt((r.nu - 1)./(r.nu - z.^2));           % studentized
  D = z.^2.*h./(1 - h)/p;                           % Cook's distance
  q = -sqrt(2)*erfcinv(2*((1:n)' - 0.5)/n);
  subplot(2, 2, 1), plot(r.fit, r.res, 'o'), title('residual against fit')
  subplot(2, 2, 2), plot(q, sort(z), 'o'), title('normal quantile plot')
  subplot(2, 2, 3), plot(1:n, z, 'o-'), title('in the order of the rows')
  subplot(2, 2, 4), plot(r.h, z, 'o'), title('residual against leverage')
  for i = find(one | abs(t) > 3 | D > 0.5)'
    fprintf('row %d: leverage %.2f, studentized %.2f, Cook %.2f\n', i, r.h(i), t(i), D(i))
  end
end
