% ch02_valleys.m  Every valley of a landscape, and the top of a trail
f = @(x, y) (x.^2 - 4).^2/20 + (y.^2 - 3).^2/10 + 0.2*x.*y + 0.1*x;
F = @(p) f(p(1), p(2));  M = zeros(0, 4);      % rows: x, y, height, starts
[X, Y] = meshgrid(linspace(-3.6, 3.6, 10));    % 100 starting points
for start = [X(:) Y(:)]'
  [p, v] = fminsearch(F, start);               % the point and its height
  same = find(hypot(M(:, 1) - p(1), M(:, 2) - p(2)) < 0.01);
  if isempty(same),  M = [M; p', v, 1];
  else  M(same, 4) = M(same, 4) + 1;  end
end
fprintf('valley (%6.3f, %6.3f)  height %7.4f  from %2d starts\n', M')
c = 6;  g = @(p) p(1)^2 + 2*p(2)^2;            % the trail g = c
r = @(t) [sqrt(c)*cos(t); sqrt(c/2)*sin(t)];   % a point of the trail
t = fminbnd(@(t) -F(r(t)), -0.4, 0.7, optimset('TolX', 1e-10));
a = jac(F, r(t));  b = jac(g, r(t));  lambda = dot(a, b)/dot(b, b);
fprintf('top of the trail (%.4f, %.4f), height %.4f\n', r(t), F(r(t)))
fprintf('lambda = %.5f, |grad f - lambda grad g| = %.1e\n', lambda, norm(a - lambda*b))
