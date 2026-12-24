function p = chi2prob(x, nu)
% P(X <= x) for the chi-square law with nu degrees of freedom
  p = gammainc(max(x, 0)/2, nu/2);
end
