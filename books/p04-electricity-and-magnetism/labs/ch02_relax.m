% ch02_relax.m  Potentials between electrodes of any shape
for N = [20 40 80]                          % a box, one wall at 1 V, three at 0
  V = zeros(N+1);  V(N+1,2:N) = 1;  V = relax(V, 0*V, 1/N);
  fprintf('N = %2d: center %.4f, halfway to the 1 V wall %.4f\n', ...
    N, V(N/2+1,N/2+1), V(3*N/4+1,N/2+1))
end
for h = [1 0.5 0.25]                        % plates 20 mm wide, 4 mm apart
  x = -30:h:30;  [X, Y] = meshgrid(x, x);   % in a grounded box of 60 mm
  up = abs(X) <= 10 & abs(Y - 2) < h/2;  dn = abs(X) <= 10 & abs(Y + 2) < h/2;
  [V, Ex, Ey] = relax(up - dn, up | dn, h/1000);      % +1 V and -1 V
  W = sum(sum(diff(V).^2)) + sum(sum(diff(V, 1, 2).^2));
  fprintf('h = %.2f mm: E in the middle %.1f V/m, C/(eps0*length) %.3f\n', ...
    h, -Ey((end+1)/2,(end+1)/2), W/2^2)
end
contour(X, Y, V, 19);  axis equal
