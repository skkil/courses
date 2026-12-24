% race.m  Three rules for one step: which one can you trust?
plan
au = 149.6e6;                               % km
for rule = 1:3
  for n = [259 518 2072]
    [t, r, v, E, h] = fly([1 0], [0 v1], T, n, rule);
    fprintf('rule %d, %4d steps: misses by %9.0f km, energy %.1e, h %.1e\n', rule, n, ...
      norm(r(end,:) - [-r2 0])*au, max(abs(E/E(1) - 1)), max(abs(h/h(1) - 1)))
  end
end
