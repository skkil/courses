% ch03_track.m  Problem 17: neon ions in three fields
e = 1.602177e-19;  u = 1.66054e-27;  O = @(r) [0; 0; 0];
M = [19.992 21.991]*u;
for k = 1:2                                          % (a) half a circle
  m = M(k);  v = sqrt(2*e*1000/m);  T = 2*pi*m/(e*0.20);
  s = track(O, @(r) [0; 0; 0.20], e/m, [0 0 0], [0 v 0], T/2);
  K = m*sum(s(:,5:7).^2, 2)/(2*e);
  fprintf('x = %.2f cm, energy %.4f to %.4f eV\n', 100*s(end,2), min(K), max(K))
end
m = M(1);  v = sqrt(2*e*1000/m);  T = 2*pi*m/(e*0.20);
s = track(@(r) [0; 1000; 0], @(r) [0; 0; 0.20], e/m, [0 0 0], [0 v 0], 5*T);
fprintf('(b) x = %.2f cm, y = %.2f cm, drift %.0f m/s\n', 100*s(end,2), 100*s(end,3), s(end,2)/(5*T))
s = track(O, @(r) [0; 0; 0.20*(1 + r(1)/2)], e/m, [0 0 0], [0 v 0], 20*T);
p = polyfit(s(:,1), s(:,3), 1);
fprintf('(c) drift along y %.0f m/s, energy %.3f eV at the end\n', p(1), m*sum(s(end,5:7).^2)/(2*e))
