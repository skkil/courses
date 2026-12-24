% ch02_radar.m  The speed of a rocket from distance readings alone
dt = 0.5;  t = 0:dt:20;
h = 0.02*t.^2;                           % true height in km
D = round(1e4*sqrt(9 + h.^2))/1e4;       % radar readings, to 0.1 m
for k = 1:numel(t)                       % the animation
  plot([0 3 3], [0 0 h(k)], 'k'), hold on
  plot([0 3], [0 h(k)], 'b')             % the radar line
  plot(3, h(k), 'r^'), hold off
  axis([0 4 0 8]), title(sprintf('t = %4.1f s', t(k)))
  drawnow
end
Dt = slopes(D, dt);                      % rate of the distance, km/s
Dm = D(2:end-1);  tm = t(2:end-1);       % slopes has no value at the ends
v = Dm.*Dt./sqrt(Dm.^2 - 9);             % from h^2 + 9 = D^2
for s = [1 2 5 10 15]
  k = round(s/dt);                       % then tm(k) = s
  fprintf('%2d s: D'' = %.4f  v = %.4f  true %.2f  error %6.2f %%\n', ...
          s, Dt(k), v(k), 0.04*s, 100*(v(k)/(0.04*s) - 1))
end
late = tm >= 5;
fprintf('largest error after 5 s: %.2f %%\n', ...
        100*max(abs(v(late)./(0.04*tm(late)) - 1)))
