function b = tailbounds(n, p, a)
% P(X >= a) for X binomial(n, p) with np < a < n: bounds of Markov,
% Chebyshev, Hoeffding, Chernoff, and the exact value.
  m = n*p;  k = a:n;  q = a/n;
  L = gammaln(n+1) - gammaln(k+1) - gammaln(n-k+1);
  exact = sum(exp(L + k*log(p) + (n-k)*log(1-p)));
  H = q*log(q/p) + (1-q)*log((1-q)/(1-p));
  b = [m/a, m*(1-p)/(a-m)^2, exp(-2*(a-m)^2/n), exp(-n*H), exact];
  fprintf('Markov %.3g  Chebyshev %.3g  Hoeffding %.3g  Chernoff %.3g  exact %.3g\n', b);
end
