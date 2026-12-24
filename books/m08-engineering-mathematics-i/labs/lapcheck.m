function e = lapcheck(f, F, s)
% LAPCHECK  largest gap between F(s) and the integral of f(t)*exp(-s*t)
% s: real numbers, at least 1 to the right of where the integral converges
e = 0;
for k = 1:numel(s)
  q = integral(@(t) f(t).*exp(-s(k)*t), 0, 50, 'RelTol', 1e-12, 'AbsTol', 1e-13);
  e = max(e, abs(q - F(s(k))));
end
end
