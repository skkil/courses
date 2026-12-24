% ch03_cans.m  Which can is full? c in I = c*M*R^2 from t^2 = 2(1+c)s/(g*sin b)
d = load('ch03_cans.txt');  s = d(:,1);     % distance (m), two columns of times (s)
sinb = 0.100/2.00;  rel = 0.002/0.100;      % 2.00 m board, end raised 100 +- 2 mm
for k = 2:3
  t2 = d(:,k).^2;
  p = polyfit(s, t2, 1);  res = t2 - polyval(p, s);         % line and what it misses
  dp = sqrt(sum(res.^2)/(numel(s) - 2)/sum((s - mean(s)).^2));     % error of slope
  c = p(1)*9.81*sinb/2 - 1;
  dc = (1 + c)*sqrt((dp/p(1))^2 + rel^2);   % independent errors add in squares
  fprintf('can %d: c = %.2f +- %.2f\n', k - 1, c, dc)
  plot(s, t2, 'o', s, polyval(p, s), '-');  hold on
end
can = @(x) 0.037 + 0*x;                     % radius 3.7 cm, length 11 cm
fprintf('full %.3f, empty %.3f\n', inertia(can, 0, 0.11), inertia(can, 0, 0.11, 1))
