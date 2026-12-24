% check.m  Tests that a wrong step would fail
plan
for rule = 1:3                              % the Earth is back after a year
  [t, r, v, E, h] = fly([1 0], [0 2*pi], 1, 5000, rule);
  fprintf('rule %d: back after a year up to %.1e, farthest %.4f\n', rule, ...
    norm(r(end,:) - r(1,:)), max(sqrt(sum(r.^2, 2))))
end
addpath('../labs')                          % stepforce.m and orbit.m
[t, r] = fly([1 0], [0 v1], T, 500, 2);  [t, q] = orbit(GM, [1 0], [0 v1], T, 500);
fprintf('rule 2 against orbit.m: %.1e\n', max(max(abs(r - q))))
[t, r] = fly([1 0], [0 v1], T, 2072, 3);  [t, q] = coast([1 0], [0 v1], T, 2072);
fprintf('rule 3 against ode45: %.1e AU\n', max(max(abs(r - q))))
