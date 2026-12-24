Shared laws for Volumes M11 and M12 (base MATLAB and Octave 8.4, no toolbox)
  tprob(t, nu)      P(T <= t),  t law with nu degrees of freedom
  tquant(p, nu)     its p-quantile;  two-sided p-value: 2*tprob(-abs(t), nu)
  chi2prob(x, nu)   P(X <= x), chi-square law;   chi2quant(p, nu)  its p-quantile
  fprob(f, a, b)    P(F <= f), F law with a (top) and b (bottom) degrees of freedom
  fquant(p, a, b)   its p-quantile
Upper tail: 1 - chi2prob(x, nu),  1 - fprob(f, a, b) or fprob(1/f, b, a) (exact far out).
Standard normal: Phi = @(z) erfc(-z/sqrt(2))/2,  quantile @(p) -sqrt(2)*erfcinv(2*p).
Checked against SciPy at 1,300 points (p from 1e-6 to 0.99999, degrees of freedom 1 to 1,000):
relative error of the probabilities below 2e-8, of the quantiles below 1e-6. Two exceptions: t quantiles
beside p = 1/2, which are nearly 0 (absolute error below 1e-8), and F quantiles that are themselves
smaller than 1e-9 (relative error up to 2e-4).
Don't use betaincinv in Octave 8.4: betaincinv(0.01, 50, 0.5) gives 0.9570 in place of 0.9355.

Other functions
  describe(x)                      summary and three pictures of a list (Chapter 1)
  mle(negloglik, start)            estimate and standard errors for any model (Chapter 1)
  tint(x, level)                   interval for the mean of normal data (Chapter 2)
  wilson(k, n, level)              interval for a share (Chapter 2)
  samplesize(delta, sigma, alpha, power), holm(p)     (Chapter 2)
  twogroup(x, y, paired), table2(a, b, c, d)          (Chapter 3)
  permtest(x, y, stat), boot(x, stat, B), gridpost(loglik, logprior, grid)   (Chapter 4)
Files that start with ch and a number are the labs. Their results are in out/.
calls.txt: 40 simulated calls in minutes (gamma law, k = 2, mean 5, rounded).
