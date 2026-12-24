% ch01_hammer.m  One blow, shorter and shorter pushes, and then any force
fprintf('cos 2t: gap %.0e\n', lapcheck(@(t) cos(2*t), @(s) s/(s^2 + 4), 1:3))
[r, p] = residue(1, [1 0.4 4]);             % H = 1/(s^2 + 0.4s + 4)
dt = 0.01;  t = 0:dt:20;
h = real(r(1)*exp(p(1)*t) + r(2)*exp(p(2)*t));
[R, P] = residue(1, [1 0.4 4 0]);           % H/s: the answer to a step
S = @(t) (t > 0).*real(R(1)*exp(P(1)*t) + R(2)*exp(P(2)*t) + R(3)*exp(P(3)*t));
figure;  plot(t, h, 'k');  hold on
for w = [0.4 0.2 0.1 0.05]
  y = (S(t) - S(t - w))/w;                  % push of the height 1/w for the time w
  plot(t, y, 'b')
  fprintf('push of %.2f s: gap to h %.4f\n', w, max(abs(y - h)))
end
g = @(t) sin(3*t).*exp(-0.3*t);             % now a force that shakes and dies out
y = respond(h, g(t), dt);
opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
[T, Y] = ode45(@(t, x) [x(2); g(t) - 0.4*x(2) - 4*x(1)], t, [0; 0], opts);
figure;  plot(t, y, 'b');  hold on;  plot(T(1:50:end), Y(1:50:end,1), 'ko')
fprintf('h*g against ode45: gap %.1e, largest y %.3f\n', max(abs(y - Y(:,1)')), max(y))
