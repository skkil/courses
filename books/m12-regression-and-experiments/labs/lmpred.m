function P = lmpred(r, X0)
% r = lm(X, y). Each row of X0 is a new row of X. The columns of P:
% fitted value, 95% interval for the mean (2), 95% interval for one new value (2)
  h = sum((X0*r.C).*X0, 2);  q = tquant(0.975, r.nu)*r.s;
  P = X0*r.b + q*[0*h, -sqrt(h), sqrt(h), -sqrt(1 + h), sqrt(1 + h)];
end
