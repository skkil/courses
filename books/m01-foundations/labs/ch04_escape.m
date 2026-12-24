% ch04_escape.m  How long does z^2 + c stay within the distance 2 from 0?
x = linspace(-2.2, 0.8, 241);  y = linspace(-1.2, 1.2, 193);
N = zeros(193, 241);
for j = 1:193
  for k = 1:241
    z = 0;  n = 0;
    while abs(z) <= 2 && n < 60
      z = z^2 + x(k) + 1i*y(j);  n = n + 1;
    end
    N(j, k) = n;
  end
end
figure;  imagesc(x, y, N);  axis xy;  axis equal
fprintf('%d points are still inside after 60 steps\n', sum(sum(N == 60)))
