function x = chi2quant(p, nu)
% the p-quantile of the chi-square law with nu degrees of freedom
  x = 2*gammaincinv(p, nu/2);
end
