function r = table2(a, b, c, d)
% Table [a b; c d], rows are groups, columns yes and no: p-values of the
% chi-square and of Fisher's exact test, odds ratio with 95% interval.
  R = a + b;  C = a + c;  N = a + b + c + d;
  X2 = N*(a*d - b*c)^2/(R*(N - R)*C*(N - C));
  r.pchi = gammainc(X2/2, 1/2, 'upper');
  k = max(0, R + C - N):min(R, C);                  % all possible first cells
  lb = @(n, k) gammaln(n+1) - gammaln(k+1) - gammaln(n-k+1);
  p = exp(lb(C, k) + lb(N - C, R - k) - lb(N, R));
  r.pexact = sum(p(p <= p(k == a)*(1 + 1e-6)));     % equally or less likely tables
  r.odds = a*d/(b*c);
  r.ci = r.odds*exp([-1.96 1.96]*sqrt(1/a + 1/b + 1/c + 1/d));
  fprintf('rates %.3f %.3f  chi2 %.2f p %.4f  exact p %.4f  odds %.2f [%.2f, %.2f]\n', ...
    a/R, c/(c + d), X2, r.pchi, r.pexact, r.odds, r.ci)
end
