Functions of Volume M12 (base MATLAB and Octave 8.4, no toolbox)
From Volume M11, unchanged: tprob, tquant, chi2prob, chi2quant, fprob, fquant, twogroup.
  lm(X, y)         least squares: prints a table. r = lm(X, y) is silent and returns
                   b, se, t, p, ci (95%), s, nu, rss, R2, F, pF, vif, fit, res,
                   h (leverage) and C = inv(X'*X). X must contain a column of ones.
  lmpred(r, X0)    fitted values at the rows of X0 with 95% intervals for the mean
                   (columns 2, 3) and for one new value (columns 4, 5)
  nested(r0, r1)   F test of a small model against a larger one that contains it
  checkfit(X, y)   four pictures of the residuals, and the rows with |studentized| > 3,
                   Cook's distance > 0.5 or leverage 1
  oneway(y, g, C)  analysis of variance for groups g, Tukey's intervals, contrasts (rows of C).
                   Groups of unequal size: the intervals are then a little too long
  tukeyq(p, k, nu) quantile of the studentized range (simulated)
  design2(k, gen)  two-level design with aliases, e.g. design2(4, {'D=ABC'})
  glmfit2(X, y, family, offset)  logistic and Poisson regression: b, se, deviance D
  ridgefit(X, y, lambda)         ridge fit, X without the column of ones
  cvridge(X, y, lambdas, K)      its K-fold cross-validation (lambdas = 0: least squares)
  lassofit(X, y, lambda)         lasso, one coefficient after the other
  pick(X, y, m)                  the m columns most correlated with y
Data (sources in the files): trees.txt, whiteside.txt, cars.txt (Chapter 1),
  peas.txt, warpbreaks.txt (Chapter 2)
