function Q = turn(P, c, n, t)
% TURN  each row of P turned by the angle t about the axis through c along n
n = n/norm(n);
Q = P;
for k = 1:size(P, 1)
  x = P(k,:) - c;
  Q(k,:) = c + cos(t)*x + sin(t)*cross(n, x) + (1 - cos(t))*dot(n, x)*n;
end
end
