function E = equil(f, a, b)
% EQUIL  equilibria of y' = f(y) on [a, b] where f changes its sign
% rows of E: y*, f'(y*); negative slope: stable, positive: unstable
y = linspace(a, b, 1000);  v = arrayfun(f, y);  E = zeros(0, 2);
for k = find(v(1:end-1).*v(2:end) <= 0 & v(2:end) ~= 0)
  s = fzero(f, y([k k+1]));
  E = [E; s, (f(s + 1e-5) - f(s - 1e-5))/2e-5];
end
end
