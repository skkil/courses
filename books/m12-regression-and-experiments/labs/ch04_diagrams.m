rng(1);  n = 100000;  e = @() randn(n, 1);  one = ones(n, 1);
fprintf('true effect 1        y on x    y on x and z\n')
for k = 1:6
  x = e();  z = e();
  switch k
    case 1, name = 'z causes only y ';  y = x + 2*z + e();
    case 2, name = 'common cause z  ';  x = z + e();  y = x + z + e();
    case 3, name = 'z in between    ';  z = x + e();  y = 0.4*x + 0.6*z + e();
    case 4, name = 'z common effect ';  y = x + e();  z = x + y + e();
    case 5, name = 'two hidden ones ';  u = e();  v = e();
            x = u + e();  y = x + v + e();  z = u + v + 0.5*e();
    case 6, name = 'z causes only x ';  u = e();
            x = z + u + e();  y = x + u + e();  zyx = [z, y, x];
  end
  a = lm([one, x], y);  b = lm([one, x, z], y);
  fprintf('%d %s %8.2f %12.2f\n', k, name, a.b(2), b.b(2))
end
C = cov(zyx);
fprintf('case 6, z as instrument: %.2f / %.2f = %.2f\n', C(1,2), C(1,3), C(1,2)/C(1,3))
