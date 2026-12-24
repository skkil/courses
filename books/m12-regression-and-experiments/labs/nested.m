function p = nested(r0, r1)
% F test of a small model against a larger one that contains it,
% r0 = lm(X0, y), r1 = lm(X1, y). Returns the p-value.
  d = r0.nu - r1.nu;  F = (r0.rss - r1.rss)/d/r1.s^2;
  p = fprob(1/max(F, 1e-99), r1.nu, d);
  if nargout == 0, fprintf('F = %.4g with %d and %d, p = %.2g\n', F, d, r1.nu, p), end
end
