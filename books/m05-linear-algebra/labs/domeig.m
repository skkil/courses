function [k, v, rate] = domeig(A, v)
% DOMEIG  dominant eigenvalue k and eigenvector v of A, from the start v
% rate: the factor by which a step shrinks the change of v (near 1: not settled)
v = v/norm(v);
for n = 1:10000
  w = A*v;  k = dot(v, w);  w = w/norm(w);
  if k < 0,  w = -w;  end                 % keep the arrow on its side
  c(n) = norm(w - v);  v = w;             % the change in step n
  if c(n) < 1e-13,  break,  end
end
m = ceil(n/2);  rate = (c(n)/c(m))^(1/(n-m));   % mean over the second half
end
