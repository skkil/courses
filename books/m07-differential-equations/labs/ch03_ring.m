% ch03_ring.m  Let it ring, read off frequency and damping, then drive it
fs = 44100;  t = (0:fs-1)'/fs;              % one second, 44100 samples
x = exp(-3*t).*sin(2*pi*440*t);             % or your own: see the text
k = find(x(2:end-1) > x(1:end-2) & x(2:end-1) >= x(3:end)) + 1;   % the peaks
wd = 2*pi*(numel(k) - 1)/(t(k(end)) - t(k(1)));     % full turns per second
p = polyfit(t(k), log(x(k)), 1);  d = -p(1);        % slope of the envelope
w0 = sqrt(wd^2 + d^2);
fprintf('frequency %.2f Hz, decay %.3f per s, damping ratio %.6f\n', wd/2/pi, d, d/w0)
[w0, z, y, M] = vibrate(1, 0.1, 1, 0, 0);   % now a body with w0 = 1, z = 0.05
w = [0.6:0.1:0.9, 0.95, 0.99:0.0025:1.005, 1.05, 1.1:0.2:1.9];  a = 0*w;
opts = odeset('RelTol', 1e-7, 'AbsTol', 1e-7);
late = linspace(200, 212, 1201);            % the free motion has died out
for j = 1:numel(w)
  f = @(t, u) [u(2); cos(w(j)*t) - 0.1*u(2) - u(1)];
  [T, U] = ode45(f, [0 late], [0; 0], opts);
  a(j) = max(abs(U(2:end,1)));
end
plot(w, M(w), 'b');  hold on;  plot(w, a, 'ko')
[top, j] = max(a);
fprintf('peak %.3f at %.4f, formula %.3f at %.4f\n', ...
  top, w(j), 1/(2*z*sqrt(1 - z^2)), sqrt(1 - 2*z^2))
fprintf('largest difference from the formula: %.1e\n', max(abs(a - M(w))))
