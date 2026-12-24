% measure.m  Steps 3 to 5 with the made-up crane
addpath('../labs')
m0 = [0 0.5 1 1.5 2];  for k = 1:5,  r0(k) = simcrane('scale', m0(k));  end
p = polyfit(m0, r0, 1);  fprintf('scale: reading = %.3f*mass + %.3f\n', p)
for c = [30 30 20 38 30; 0 0 0 0 25; 1 2 1.5 1 1.5]
  N = crane(c(1), c(2), c(3))/9.81;
  for cable = [1 3]
    r = (simcrane(c(1), c(2), c(3), cable, 1) - p(2))/p(1);
    fprintf('a = %d, psi = %2d, m = %.1f, cable %d: %.3f, plan %.3f, off %.1f%%\n', ...
      c, cable, r, N(2 + cable), 100*(r/N(2 + cable) - 1))
  end
end
for psi = 30:0.5:45
  [r, s] = simcrane(30, psi, 0.5, 1, 1);  if ~strcmp(s, 'holds'),  break,  end
end
fprintf('%.1f degrees: %s\n', psi, s)
for m = 1:0.01:2
  [r, s] = simcrane(30, 0, m, 1);  if ~strcmp(s, 'holds'),  break,  end
end
fprintf('%.2f kg: %s\n', m, s)
