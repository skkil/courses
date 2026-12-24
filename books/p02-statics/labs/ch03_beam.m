% length 8, supports, force [x P], load [x1 x2 w1 w2]; kN and m
[x, V, M, R] = beamvm(8, [0 6], [8 4], [0 8 2 2]);
[top, i] = max(M);  [low, j] = min(M);
fprintf('reactions %.2f and %.2f kN; end: V = %.2f, M = %.2f\n', R, V(end), M(end))
fprintf('M = %.2f at %.2f m and %.2f at %.2f m\n', top, x(i), low, x(j))
d = load('ch03_chain.txt');  X = d(:,1);  Y = d(:,2);   % points of a chain, in m
p = polyfit(X, Y, 2);                                   % the best parabola
f = @(q, x) q(1)*cosh((x - q(2))/q(1)) + q(3);          % q = [a, x0, height]
q = fminsearch(@(q) sum((f(q, X) - Y).^2), [0.3 0.6 0]);
miss = @(r) 1000*sqrt(mean(r.^2));  t = linspace(min(X), max(X), 200);
fprintf('parabola misses by %.1f mm, ', miss(polyval(p, X) - Y))
fprintf('catenary by %.1f mm, a = %.3f m\n', miss(f(q, X) - Y), q(1))
plot(X, Y, 'ko'), hold on, plot(t, polyval(p, t), 'r--'), plot(t, f(q, t), 'b')
