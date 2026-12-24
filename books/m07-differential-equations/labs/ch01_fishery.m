% ch01_fishery.m  Raise the catch step by step until the stock is gone
opts = odeset('RelTol', 1e-9, 'AbsTol', 1e-9);
[t, y] = ode45(@(t, y) y - t, [0 4], 0.5, opts);       % a known solution
fprintf('largest error of the test: %.0e\n', max(abs(y - (t + 1 - exp(t)/2))))
r = 0.8;  K = 10;  grow = @(y) r*y*(1 - y/K);          % thousand tons, years
fprintf('catch  stock      share  stock  catch\n')
y1 = K;  y2 = K;                                       % two full seas
for h = 0:0.4:2.4
  E = h/2.4*r;                                         % share from 0 to r
  [t, y] = ode45(@(t, y) (grow(y) - h)*(y > 0), [0 60], y1, opts);
  y1 = max(y(end), 0);
  [t, y] = ode45(@(t, y) grow(y) - E*y, [0 60], y2, opts);  y2 = y(end);
  fprintf('%4.1f  %6.3f     %5.3f  %6.3f  %5.3f\n', h, y1, E, y2, E*y2)
  plot(h, y1, 'ko', E*y2, y2, 'b*'),  hold on
end
xlabel('yearly catch'),  ylabel('stock after 60 years')
