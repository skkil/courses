function p = fprob(f, a, b)
% P(F <= f) for the F law with a (top) and b (bottom) degrees of freedom
  f = max(f, 0);
  p = betainc(a.*f./(a.*f + b), a/2, b/2);
end
