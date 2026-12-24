function F = cubeflux(a)
% CUBEFLUX  flux of a charge at (a, 0, 0) with q/eps0 = 1 through the faces
% x = -1, x = 1, y = -1, y = 1, z = -1, z = 1 of a cube  (Chapter 1, lab, (d))
n = 40;  h = 2/n;  s = -1 + h*((1:n) - 0.5);  [u, v] = meshgrid(s);
F = zeros(1, 6);
for f = 1:6
  c = ceil(f/2);  P = zeros(n^2, 3);  P(:,c) = (-1)^f;
  P(:, setdiff(1:3, c)) = [u(:) v(:)];
  E = efield([a 0 0], 8.85419e-12, P);  F(f) = (-1)^f*sum(E(:,c))*h^2;
end
end
