% ch01_machine.m  Rounding, four root finders, and a position
u = 1;  while 1 + u > 1,  u = u/2;  end
fprintf('1 + u == 1 from u = %.3e = 2^(%d)\n', u, log2(u))
d = single(0.1);  s = single(0);  t = s;  c = s;
for k = 1:1e6
  s = s + d;                                      % plain sum
  y = d - c;  z = t + y;  c = (z - t) - y;  t = z;     % compensated sum
end
fprintf('0.1 a million times: %.2f plain, %.2f compensated\n', s, t)
f = @(E) E - 0.5*sin(E) - 1;  df = @(E) 1 - 0.5*cos(E);
r = 1.498701133517848;  x = ones(4, 9);  x(3, 2) = 2;  a = 1;  b = 2;
for k = 1:8
  m = (a + b)/2;  x(1, k+1) = m;                  % bisection
  if f(m) > 0,  b = m;  else,  a = m;  end
  x(2, k+1) = 1 + 0.5*sin(x(2, k));               % fixed point
  x(4, k+1) = x(4, k) - f(x(4, k))/df(x(4, k));   % Newton
end
for k = 1:5                                       % secant
  p = x(3, k);  q = x(3, k+1);  x(3, k+2) = q - f(q)*(q - p)/(f(q) - f(p));
end
e = abs(x - r);
fprintf('%8.1e  %8.1e  %8.1e  %8.1e\n', e(:, 1:6))
P = [0 0; 8 16; 11 -2];  d = [5.6; 13.6; 10.6];   % masts, measured distances
R = @(z) sqrt((z(1) - P(:, 1)).^2 + (z(2) - P(:, 2)).^2);
F = @(z) R(z) + z(3) - d;
J = @(z) [(z(1) - P(:, 1))./R(z), (z(2) - P(:, 2))./R(z), ones(3, 1)];
fprintf('x = %.6f, y = %.6f, clock %.6f\n', newtonsys(F, J, [5; 5; 0]))
