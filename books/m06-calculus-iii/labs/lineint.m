function W = lineint(P, Q, x, y)
% integral of P dx + Q dy along the points (x(k), y(k))
a = 1:numel(x)-1;  b = a + 1;
xm = (x(a) + x(b))/2;  ym = (y(a) + y(b))/2;
Pm = (P(x(a), y(a)) + 4*P(xm, ym) + P(x(b), y(b)))/6;
Qm = (Q(x(a), y(a)) + 4*Q(xm, ym) + Q(x(b), y(b)))/6;
W = sum(Pm.*(x(b) - x(a)) + Qm.*(y(b) - y(a)));
end
