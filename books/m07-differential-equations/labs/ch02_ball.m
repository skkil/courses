% ch02_ball.m  Test the orders, then fly a ball through the air
f = @(t, y) y - t;  exact = 3 - exp(2)/2;              % y(2) for y(0) = 1/2
n = 20*2.^(0:5);  c = 'rgb';  p = [1 2 4];
for j = 1:3
  for i = 1:6
    [t, Y] = odefix(f, [0 2], 0.5, n(i), p(j));  e(i) = abs(Y(end) - exact);
  end
  a = polyfit(log(2./n), log(e), 1);                   % slope of the line
  fprintf('order %d: error %.1e with 20 steps, slope %.2f\n', p(j), e(1), a(1))
  loglog(2./n, e, [c(j) 'o-']),  hold on
end
g = 9.8;  w = 35*pi/180;  s0 = [0; 0; 40*cos(w); 40*sin(w)];     % x, y, x', y'
opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
for k = [0 0.005]                                      % drag k*speed^2
  F = @(t, s) [s(3); s(4); -k*norm(s(3:4))*s(3); -g - k*norm(s(3:4))*s(4)];
  [t, Y] = odefix(F, [0 5], s0, 1000, 4);
  i = find(Y(:, 2) >= 0, 1, 'last');                   % last point in the air
  T = t(i) + interp1(Y([i i+1], 2), [0 t(2)], 0);      % the time of landing
  [t, Z] = ode45(F, [0 T], s0, opts);
  fprintf('k = %.3f: lands after %.3f s at %.3f m, height %.0e m there\n', ...
          k, T, Z(end, 1), Z(end, 2))
end
