% ch04_wave.m  A pulse of E and B on a line, stepped by Maxwell's equations
c = 299792458;  dx = 0.01;  n = 600;              % 6 m, metal at both ends
for S = [1 0.5 1.02]                              % S = c*dt/dx
  dt = S*dx/c;  E = zeros(1, n+1);  B = zeros(1, n);   % B stands for c*B
  P = zeros(1, round(1000/S));                    % what a probe at 4 m sees
  for k = 1:numel(P)
    B = B - S*diff(E);                            % dB/dt = -dE/dx
    E(2:n) = E(2:n) - S*diff(B);                  % dE/dt = -c^2 dB/dx
    E(1) = exp(-((k*dt - 1.5e-9)/0.5e-9)^2);      % the source makes one pulse
    P(k) = E(401);
  end
  if max(abs(E)) > 10, fprintf('S = %.2f: blows up\n', S), continue, end
  [p, i] = max(P);  [q, j] = min(P);
  fprintf('S = %.2f: speed %.4f c, ', S, 4/((i*dt - 1.5e-9)*c))
  fprintf('back at 4 m after %.2f ns with height %.2f\n', (j - i)*dt*1e9, q)
end
