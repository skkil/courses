function r = lm(X, y)
% Least squares fit of y = X*b + error. X has a column of ones.
% lm(X, y) prints a table; r = lm(X, y) returns all parts and prints nothing.
  [n, p] = size(X);  y = y(:);
  if rank(X) < p || n == p, error('Dependent columns, or no rows to spare.'), end
  [Q, R] = qr(X, 0);  T = inv(R);
  r.b = R\(Q'*y);  r.C = T*T';                     % C = inv(X'*X)
  r.fit = X*r.b;  r.res = y - r.fit;  r.h = sum(Q.^2, 2);   % h: diagonal of H
  r.rss = sum(r.res.^2);  r.nu = n - p;  r.s = sqrt(r.rss/r.nu);
  r.se = r.s*sqrt(diag(r.C));  r.t = r.b./r.se;
  r.p = 2*tprob(-abs(r.t), r.nu);
  r.ci = r.b + tquant(0.975, r.nu)*r.se*[-1 1];    % 95% intervals
  r.vif = diag(r.C).*sum((X - mean(X)).^2)';       % variance inflation
  tss = sum((y - mean(y)).^2);  r.R2 = 1 - r.rss/tss;
  r.F = (tss - r.rss)/max(p - 1, 1)/r.s^2;         % all but the constant
  r.pF = fprob(1/max(r.F, 1e-99), r.nu, max(p - 1, 1));
  if nargout == 0
    fprintf('  j         b        SE       t        p    95%% interval           VIF\n')
    fprintf('%3d %9.4g %9.3g %7.2f %8.2g   [%.4g, %.4g]  %.3g\n', ...
      [1:p; r.b'; r.se'; r.t'; r.p'; r.ci'; r.vif'])
    fprintf('s = %.4g with %d degrees of freedom, R2 = %.4f, F = %.4g (p = %.2g)\n', ...
      r.s, r.nu, r.R2, r.F, r.pF)
  end
end
