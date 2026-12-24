% least_metal.m  the best can, found in three ways, beside a real one (cm, g)
d = 6.60;  H = 11.52;                    % put your own measurements here
k = 0.30/0.11;                           % thickness of the ends / of the side
V = pi*(d/2)^2*H;                        % the cylinder around the can
fprintf('V = %.1f cm^3, known to %.1f percent\n', V, 100*(2*0.05/d + 0.05/H))

for k = [1 k]                            % first the same thickness everywhere
  A   = @(r) 2*pi*k*r^2 + 2*V/r;
  dA  = @(r) 4*pi*k*r - 2*V/r^2;
  ddA = @(r) 4*pi*k + 4*V/r^3;
  test = max(abs((A(3.001) - A(2.999))/0.002 - dA(3)), abs((dA(3.001) - dA(2.999))/0.002 - ddA(3)));
  r1 = (V/(2*pi*k))^(1/3);
  r2 = newton(dA, ddA, 2);
  r3 = fminbnd(A, 1, 10, optimset('TolX', 1e-6));
  fprintf('\nends %.2f times as thick as the side; test of A'' and A'''': %.0e\n', k, test)
  fprintf('radius: formula %.5f, Newton %.5f, fminbnd %.5f\n', r1, r2, r3)
  fprintf('largest difference %.0e mm\n', 10*max(abs([r2 r3] - r1)))
  h = V/(pi*r1^2);
  fprintf('best height %.2f, height/diameter %.3f\n', h, h/(2*r1))
  fprintf('the real can has %.3f and needs %.1f percent more metal\n', H/d, 100*(A(d/2)/A(r1) - 1))
end
fprintf('\nwith a side of 0.11 mm the real can should weigh %.1f g\n', 2.70*0.011*A(d/2))
