function n = taylordeg(r, tol, M)
% smallest n with M*r^(n+1)/(n+1)! <= tol, for |x - a| <= r and |f^(n+1)| <= M
n = 0;  bound = M*r;
while bound > tol
  n = n + 1;  bound = bound*r/(n + 1);
end
end
