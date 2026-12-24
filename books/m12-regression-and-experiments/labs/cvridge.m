function r = cvridge(X, y, lambdas, K)
% K-fold cross-validation of ridge fits. X without a column of ones;
% lambdas = 0 is plain least squares. The columns are scaled inside each fold.
% r.err, r.se: squared error on left-out rows for each lambda, with its SE
% r.lambda, r.b, r.df: the best lambda, and its fit to all rows
  n = numel(y);  y = y(:);  fold = mod(randperm(n), K)' + 1;
  E = zeros(n, numel(lambdas));
  for k = 1:K
    out = fold == k;  Xo = [ones(sum(out), 1), X(out,:)];
    for j = 1:numel(lambdas)
      E(out,j) = (y(out) - Xo*ridgefit(X(~out,:), y(~out), lambdas(j))).^2;
    end
  end
  r.err = mean(E, 1);  r.se = std(E, 0, 1)/sqrt(n);
  [~, j] = min(r.err);  r.lambda = lambdas(j);
  [r.b, r.df] = ridgefit(X, y, r.lambda);
end
