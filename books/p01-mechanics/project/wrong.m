% wrong.m  Late starts, a bad burn, and the correction
plan
au = 149.6e6;  target = [-r2 0];
earth = @(d) deal([cos(2*pi*d/day) sin(2*pi*d/day)], 2*pi*[-sin(2*pi*d/day) cos(2*pi*d/day)]);
[t, r] = coast([1 0], [0 v1], T - 1/day, 2);            % one day late, same push
w = 2*pi/day;  p = r(end,:)*[cos(w) sin(w); -sin(w) cos(w)];
fprintf('one day late: misses Mars by %.2e km\n', norm(p - target)*au)
for d = [1 10 30 60]
  [p, u] = earth(d);  v = aim(p, target, T - d/day, u*v1/(2*pi));
  fprintf('  %2d days late, aimed again: burn %.2f km/s\n', d, norm(v - u)*kms)
end
fast = [0 v1 + 0.010/kms];                              % 10 m/s too much
[t, r] = coast([1 0], fast, T, 2);
fprintf('10 m/s too fast: misses by %.2e km\n', norm(r(end,:) - target)*au)
for d = [5 20 100 200 250]
  [t, r, v] = coast([1 0], fast, d/day, 2);  p = r(end,:);  u = v(end,:);
  c = aim(p, target, T - d/day, u) - u;
  [t, r] = coast(p, u + 1.02*c, T - d/day, 2);          % this burn is 2% too large
  fprintf('  day %3d: correction %6.1f m/s, 2%% error misses by %7.0f km\n', ...
    d, norm(c)*kms*1000, norm(r(end,:) - target)*au)
end
