% run_board.m  steady and transient temperature of the board, air at 25 C
for n = [1 2 4]
  [A, q] = board(n);  [v, res] = cgsolve(A, q, 1e-10);
  g = 0.005/n;  out = 2*10*g^2*sum(v);              % W, through both faces
  fprintf('%4d cells, %3d steps: hottest %.2f C, coolest %.2f C, out/in %.5f\n', ...
    numel(q), numel(res), 25 + max(v), 25 + min(v), out/sum(q))
end
n = 2;  [A, q, x, y, w] = board(n);  g = 0.005/n;   % now the heating, from cold
[v, res] = cgsolve(A, q, 1e-10);  [top, j] = max(v);
f = @(t, u) (q - A*u)/w;  J = @(t, u) -A/w;  T = 1200;
for m = [60 120 240]
  [t, V] = bdf2(f, J, [0 T], 0*q, m);
  hot = @(s) 25 + cubspline(t, V(:, j), s, [q(j)/w 0]);
  t80 = saferoot(@(s) hot(s) - 80, 10, T, 1e-6);
  loss = @(s) 20*g^2*cubspline(t, sum(V, 2), s, [sum(q)/w 0]);     % W
  lost = adapt(loss, 0, T, 1e-3);  kept = w*sum(V(end, :));        % J
  fprintf('%3d time steps: 80 C after %.2f s, (lost + kept)/made %.5f\n', ...
    m, t80, (lost + kept)/(sum(q)*T))
end
i = t >= 300 & t <= 900;                            % the way to the steady state
c = qrfit([ones(sum(i), 1), t(i)], log(top - V(i, j)));
fprintf('slowest decay: %.2f s, by hand %.2f s\n', -1/c(2), w/(20*g^2))
[A, q, x, y] = board(4);  v = cgsolve(A, q, 1e-10);     % picture
contourf(x, y, 25 + reshape(v, numel(x), numel(y))', 50:5:85),  axis equal
xlabel('x (mm)'),  ylabel('y (mm)'),  colorbar,  title('temperature (C)')
print('board.png', '-dpng', '-r150')
