% ch01_areas.m  Distance from speeds, and e as an area
h = 2;                                   % 1. a reading every 2 s, in m/s
v = [0 6.1 11.5 17.4 22.9 27.8 33.3 38.0 43.1 47.3 52.2 56.1 60.6 64.3 68.5 72.0];
lo = [0, cumsum(v(1:end-1)*h)];          % at least this far, by left sums
up = [0, cumsum(v(2:end)*h)];            % at most this far, by right sums
fprintf('after 30 s: %.1f m to %.1f m\n', lo(end), up(end))
fprintf('gap %.1f, (last - first)*h = %.1f\n', up(end) - lo(end), (v(end) - v(1))*h)
L = @(x) integral(@(t) 1./t, 1, x, 'RelTol', 1e-12, 'AbsTol', 1e-12);
x = 2;                                   % 2. solve L(x) = 1 by Newton
for k = 1:4
  x = x - (L(x) - 1)*x;                  % the slope of L is 1/x
  fprintf('%.12f  area %.12f\n', x, L(x))
end
