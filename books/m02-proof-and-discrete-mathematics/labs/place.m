function n = place(p, q)
% The place of p/q (in lowest terms) in the list of frac.m
if p == q
  n = 1;
elseif p < q
  n = 2*place(p, q - p);
else
  n = 2*place(p - q, q) + 1;
end
end
