function T = plateat(g, h)
% PLATEAT  the grid solution at the nine points, for the loss h in W/(m^2 K)
[U, rr, tt] = plategrid(g, 2*h*0.15^2/(54*0.003), 20, 25, 72);
[r, th] = platepoints();  T = zeros(size(r));
for n = 1:numel(r)
  [~, i] = min(abs(rr - r(n)));  [~, j] = min(abs(tt - th(n)));
  T(n) = U(j, i);
end
T(1) = mean(U(:, 1));                       % the center
end
