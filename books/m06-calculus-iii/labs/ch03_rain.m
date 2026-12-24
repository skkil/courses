% ch03_rain.m  Integrals over a disk and a crooked county, by adding cells
fprintf('  n   error with squares   error with polar cells\n')
for n = [25 100 400]
  h = 2/n;  [X, Y] = meshgrid(-1 + h/2 : h : 1);  % centers of the squares
  S = maskint(X.^2, X.^2 + Y.^2 <= 1, h^2);
  dr = 1/n;  dt = 2*pi/n;
  [r, t] = meshgrid(dr/2 : dr : 1, dt/2 : dt : 2*pi);
  P = sum(sum((r.*cos(t)).^2 .* r))*dr*dt;        % the factor r
  fprintf('%3d  %18.6f  %21.6f\n', n, S - pi/4, P - pi/4)
end
[x, y, R, px, py] = raindata();  [X, Y] = meshgrid(x, y);
county = inpolygon(X, Y, px, py);                 % true for cells inside
[W, A, m] = maskint(R, county, 1);                % mm times square km
fprintf('%d square km, %.2f million cubic m, %.2f mm on average\n', A, W/1000, m)
imagesc(x, y, R.*county), axis xy equal tight, hold on, colorbar   % color scale
plot([px px(1)], [py py(1)], 'k')
