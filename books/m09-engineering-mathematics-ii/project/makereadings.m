% makereadings.m  THE SUPPLIED SIMULATION. No plate was measured.
% It calculates a plate with loss to the air and with a rim that changes
% gradually, adds errors, and prints the numbers that stand in readings.m.
% Steel, k = 54 W/(m K), 3 mm thick, radius 0.15 m, air 20 C on both sides.
h = 8.3;  m2 = 2*h*0.15^2/(54*0.003);  m = sqrt(m2);
rim = @(t) 30 + 25*tanh(sin(t)/0.12);
[r, th] = platepoints();
p = (0:719)*2*pi/720;  T = zeros(size(r));
for n = 0:60                                % series with Bessel functions I_n
  a = 2*mean((rim(p) - 20).*cos(n*p));  b = 2*mean((rim(p) - 20).*sin(n*p));
  if n == 0, a = a/2; end
  T = T + besseli(n, m*r)/besseli(n, m).*(a*cos(n*th) + b*sin(n*th));
end
err = [0.21 -0.34 0.12 0.38 -0.27 -0.09 0.30 -0.41 0.16];  % drawn once, sd 0.3
fprintf('%.1f ', 20 + T + err);  fprintf('\n')
a = -20:5:20;  err = [0.2 -0.3 0.1 0.4 -0.2 0.3 -0.1 -0.4 0.2];
fprintf('%.1f ', rim(a*pi/180) + err);  fprintf('\n%.4f %.3f\n', m2, std(err))
