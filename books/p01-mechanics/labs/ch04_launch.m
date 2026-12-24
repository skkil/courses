% ch04_launch.m  Launch at (1,0) with f times the speed of a circle. GM = 1.
f = 1.2;  T = 2*pi/(2 - f^2)^1.5;           % a = 1/(2 - f^2) from vis-viva
[t, r, v, E] = orbit(1, [1 0], [0 f], T, 6000);         % one whole turn
A = abs(r(1:end-1,1).*r(2:end,2) - r(1:end-1,2).*r(2:end,1))/2;  % thin triangles
A = sum(reshape(A, 1000, 6));               % the areas of six equal times
plot(r(:,1), r(:,2), 'b', r(1:1000:end,1), r(1:1000:end,2), 'ko');  axis equal
fprintf('farthest %.4f, formula %.4f, back at the start up to %.1e\n', ...
  max(sqrt(sum(r.^2, 2))), f^2/(2 - f^2), norm(r(end,:) - r(1,:)))
fprintf('energy moves by %.1e, areas %.6f to %.6f, h*T/12 = %.6f\n', ...
  max(abs(E/E(1) - 1)), min(A), max(A), f*T/12)
for f = [1.4 1.41 1.42 1.5]                 % now harder and harder
  [t, r, v, E] = orbit(1, [1 0], [0 f], 2600, 130000);  s = sqrt(sum(r.^2, 2));
  fprintf('f = %.2f: E = %7.4f, comes back: %d, farthest %4.0f\n', ...
    f, E(1), any(diff(s) < 0), max(s))
end
