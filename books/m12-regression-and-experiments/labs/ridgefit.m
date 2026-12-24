function [b, df] = ridgefit(X, y, lambda)
% Ridge fit. X has no column of ones: the constant is added and not penalized,
% the columns are brought to mean 0 and spread 1. b(1) is the constant, and b
% belongs to the columns as you gave them. df: effective number of parameters.
  mx = mean(X);  sx = std(X);  sx(sx == 0) = 1;
  [U, S, V] = svd((X - mx)./sx, 'econ');  d = diag(S);
  keep = d > 1e-10*d(1);  U = U(:,keep);  V = V(:,keep);  d = d(keep);
  c = V*(d./(d.^2 + lambda).*(U'*(y - mean(y))));
  b = [mean(y) - (mx./sx)*c; c./sx'];
  df = 1 + sum(d.^2./(d.^2 + lambda));
end
