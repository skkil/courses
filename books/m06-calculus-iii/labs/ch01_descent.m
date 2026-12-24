% ch01_descent.m  A land with two valleys: its map, and walks downhill
f = @(x, y) x.^4/4 - x.^2 + x/4 + (y - x/2).^2;
F = @(p) f(p(1), p(2));                    % the same for a column p = [x; y]
[X, Y] = meshgrid(-2:0.2:2, -2:0.2:2);  Z = f(X, Y);
surf(X, Y, Z),  figure, contour(X, Y, Z, -1.5:0.25:4), hold on, axis equal
[P, Q] = gradient(Z, 0.2);  quiver(X, Y, -P, -Q)    % slopes from the table
for start = [-2 -0.5 0.5 2; 2 1 2 -2]      % each column is one start
  w = start;  way = w;
  while norm(jac(F, w)) > 1e-6
    w = w - 0.1*jac(F, w)';  way = [way w];         % step size 0.1
  end
  plot(way(1, :), way(2, :), 'k.-')
  fprintf('(%4.1f,%4.1f) -> (%.4f, %.4f)  f = %.4f  %d steps\n', ...
          start, w, F(w), size(way, 2) - 1)
end
