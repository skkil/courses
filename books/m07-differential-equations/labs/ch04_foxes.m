% ch04_foxes.m  A saddle, a circle of foxes and rabbits, and two weathers
opts = odeset('RelTol', 1e-10, 'AbsTol', 1e-10);
A = [1 1; 4 1];  disp(portrait(A)),  disp(eig(A)')
[t, X] = ode45(@(t, x) A*x, [0 0.5 1], [1; 0], opts);
fprintf('expm against ode45: %.0e\n', norm(expm(A)*[1; 0] - X(end,:)'))
f = @(t, x) [x(1)*(1 - 0.1*x(2)); x(2)*(-0.5 + 0.02*x(1))];
H = @(x, y) 0.02*x - 0.5*log(x) + 0.1*y - log(y);
[t, X] = ode45(f, linspace(0, 60, 6001), [60; 10], opts);
figure;  plot(X(:,1), X(:,2), 'b');  hold on;  plot(25, 10, 'ko')
h = H(X(:,1), X(:,2));  fprintf('H drifts by %.0e\n', max(abs(h - h(1))))
k = find(X(1:end-1,2) < 10 & X(2:end,2) >= 10);      % foxes rise through 10
m = mean(X(k(1)+1:k(2), :));                         % over one time around
fprintf('cycle %.2f, means %.2f rabbits, %.2f foxes\n', t(k(2)) - t(k(1)), m)
g = @(t, x) [10*(x(2) - x(1)); x(1)*(28 - x(3)) - x(2); x(1)*x(2) - 8/3*x(3)];
[t, X] = ode45(g, linspace(0, 40, 4001), [1; 1; 20], opts);
[t, Y] = ode45(g, t, [1 + 1e-6; 1; 20], opts);
d = sqrt(sum((X - Y).^2, 2));  figure;  semilogy(t, d, 'b')
k = find(d > 1, 1);  p = polyfit(t(1:k), log(d(1:k)), 1);
fprintf('Lorenz: 1e-6 has become 1 at t = %.1f, growth rate %.2f\n', t(k), p(1))
