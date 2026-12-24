% ch01_edge.m  What the inside does when you know the edge
L = 0.1;  a = 1.2e-5;  n = 1:2:99;                % slab, 50 terms
mid = @(t) sum(870*4./(n*pi).*sin(n*pi/2).*exp(-a*(n*pi/L).^2*t));
t1 = fzero(@(t) mid(t) - 70, [50 500]);
t2 = L^2/(a*pi^2)*log(870*4/pi/70);
fprintf('center at 100 C: 50 terms %.2f s, one term %.2f s\n', t1, t2)
f = @(x) 870*ones(size(x));  h = [Inf 3000 40]/45;  % h/k in 1/m
t = [t1 600 3600];
for j = 1:3
    [u, x] = heatrod(f, L, a, t, [h(j) h(j)]);
    fprintf('h/k = %6.2f: center %6.1f %6.1f %6.1f C\n', h(j), 30 + u(200, :))
end
N = 40;  U = zeros(N + 1);  U(1, :) = 100;  i = 2:N;     % plate, top edge hot
for s = 1:6000                                    % mean of four neighbors
    U(i, i) = (U(i-1, i) + U(i+1, i) + U(i, i-1) + U(i, i+1))/4;
end
n = 1:2:199;  q = @(y) sum(400./(n*pi).*sin(n*pi/2).* ...
    exp(-n*pi*(1 - y)).*(1 - exp(-2*n*pi*y))./(1 - exp(-2*n*pi)));
fprintf('plate: center %.3f and %.3f, ', U(21, 21), q(0.5))
fprintf('near the top %.3f and %.3f\n', U(11, 21), q(0.75))
g = @(p) 100*(p < pi);  r = [0 0.5 0.9];  th = [0 pi/2 pi/4];  % half a hot rim
exact = 50 + 100/pi*atan(2*r.*sin(th)./(1 - r.^2));
fprintf('disc: %.4f %.4f %.4f, largest error %.0e\n', ...
    poissondisc(g, r, th), max(abs(poissondisc(g, r, th) - exact)))
contour(0:1/N:1, 1:-1/N:0, U, 10:10:90);  axis equal
