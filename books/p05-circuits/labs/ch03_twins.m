% ch03_twins.m  One equation, two bodies: a mass on a spring and a circuit
m = 0.250;  c = 1.00;  k = 40;      F = 2;    % kg, N s/m, N/m, a steady push in N
L = 10e-3;  R = 100;   C = 100e-9;  V = 1;    % henry, ohm, farad, volt
P = [m c k F; L R 1/C V];
s = linspace(0, 30, 3001);  y = zeros(2, 3001);
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-12);
for j = 1:2
  a = P(j,1);  b = P(j,2);  d = P(j,3);  f = P(j,4);    % a x'' + b x' + d x = f
  w0 = sqrt(d/a);  z = b/(2*sqrt(a*d));
  [t, u] = ode45(@(t, u) [u(2); (f - b*u(2) - d*u(1))/a], s/w0, [0; 0], opts);
  y(j,:) = u(:,1)'*d/f;                       % x in units of its final value
  fprintf('w0 = %8.1f per s, damping ratio %.4f, overshoot %.4f, formula %.4f\n', ...
    w0, z, max(y(j,:)) - 1, exp(-pi*z/sqrt(1 - z^2)))
end
fprintf('largest difference of the two curves: %.1e\n', max(abs(y(1,:) - y(2,:))))
[err, msg] = system('ngspice -b ch03_ring.cir 2>&1');      % writes ch03_ring.txt
N = load('ch03_ring.txt');  r = interp1(N(:,1)*w0, N(:,2), s, 'spline');
fprintf('ngspice: overshoot %.4f, largest difference %.1e\n', ...
  max(r) - 1, max(abs(r - y(2,:))))
plot(s, y(1,:), 'b');  hold on;  plot(s, y(2,:), 'k--');  xlabel('w0*t')
