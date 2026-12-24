% ch03_valleys.m  A ray of light, then a function with many valleys
T = @(x) sqrt(1 + x.^2) + 1.33*sqrt(1 + (1 - x).^2);
x = fminbnd(T, 0, 1);
ratio = (x/sqrt(1 + x^2)) / ((1 - x)/sqrt(1 + (1 - x)^2));
fprintf('crossing at x = %.4f, ratio of sines %.4f\n', x, ratio)
f = @(x) sin(4*x) + x.^2/10;
x = fminbnd(f, -6, 6);
fprintf('one search on [-6, 6]: x = %.4f, f = %.4f\n', x, f(x))
[x, y] = valleys(f, -6, 6, 200);
low = min(y);
fprintf('%d valleys, the lowest at x = %.4f, f = %.4f\n', numel(x), x(y == low), low)
