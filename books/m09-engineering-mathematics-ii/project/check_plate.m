% check_plate.m  three solutions without loss, then the readings
g = @(t) 30 + 25*sign(round(sin(t)*1e9));   % 55 above, 5 below, 30 at the jumps
[r, th] = platepoints();  row = @(s, T) fprintf('%-8s%s\n', s, sprintf('%7.2f', T));
[U, rr, tt] = plategrid(@(t) 7 + 3*cos(2*t), 0, 20, 25, 72);
fprintf('test with 7 + 3 r^2 cos 2t: %.4f\n', max(max(abs(U - 7 - 3*cos(2*tt')*rr.^2))))
a = platemap(r, th);  b = plateseries(r, th, 31);  c = plateat(g, 0);
row('map', a);  row('series', b);  row('grid', c);
fprintf('largest difference %.3f\n', max([abs(a - b) abs(a - c) abs(b - c)]))
Tr = readings();  miss = @(T) sqrt(mean((T - Tr).^2));
row('read', Tr);  fprintf('without loss: miss %.2f\n', miss(a))
h = fminbnd(@(h) miss(plateat(g, h)), 0, 40);
row('fitted', plateat(g, h));  fprintf('h = %.1f: miss %.2f\n', h, miss(plateat(g, h)))
for h = [0 4 6 7 7.5 8 8.5 9 10 12]
  fprintf('h = %4.1f: miss %.2f\n', h, miss(plateat(g, h)))
end
