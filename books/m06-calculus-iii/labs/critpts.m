function M = critpts(f, xs, ys)
% critical points of f(x, y), by Newton's method from every start (x, y)
% rows of M: x, y, value, type (1 minimum, -1 maximum, 0 saddle, NaN unknown)
G = @(p) jac(@(q) f(q(1), q(2)), p)';  M = zeros(0, 4);
[X, Y] = meshgrid(xs, ys);
for p = [X(:) Y(:)]'                           % each column is one start
  for k = 1:30
    H = jac(G, p);                             % the Hessian matrix
    if rcond(H) > 1e-8,  p = p - H\G(p);  end
  end
  new = all(hypot(M(:, 1) - p(1), M(:, 2) - p(2)) > 0.01);
  if new && norm(G(p)) < 1e-8 && norm(p) < 2*max(abs([xs ys]))
    e = eig((H + H')/2);  type = (min(e) > 0) - (max(e) < 0);
    if min(abs(e)) < 1e-3,  type = NaN;  end
    M = [M; p', f(p(1), p(2)), type];
  end
end
M = sortrows(M, 3);                            % lowest value first
end
