% ch01_fall.m  A mouse, a person and a horse fall through the air for 6 s
g = 9.81;  m = [0.02 80 500];  k = 0.6*[0.0033 0.70 2.4];   % drag k*v^2
for j = 1:3
  F = @(t, x, v) m(j)*g - k(j)*abs(v)*v;                    % down is positive
  vt = sqrt(m(j)*g/k(j));  exact = @(t) vt*tanh(g*t/vt);
  for i = 1:3
    [t, x, v] = stepforce(F, m(j), 0, 0, 6, 100*2^i);  e(i) = max(abs(v - exact(t)));
  end
  [s, y] = ode45(@(t, y) [y(2); F(t, y(1), y(2))/m(j)], [0 6], [0; 0]);
  e(4) = max(abs(y(:,2) - exact(s)));  plot(t, v);  hold on
  fprintf('vt %.2f, errors %.4f %.4f %.4f, ode45 %.0e, ', vt, e)
  [~, i] = min(abs(x - 50));  fprintf('after %.0f m %.2f m/s\n', x(i), v(i))
end
