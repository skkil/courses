function r = twogroup(x, y, paired)
% Difference mean(y) - mean(x) with 95% interval, p-value and size in
% standard deviations. paired = true: x(i) and y(i) belong together.
  x = x(:);  y = y(:);  r.diff = mean(y) - mean(x);
  if paired
    n = numel(x);  se = std(y - x)/sqrt(n);  nu = n - 1;
  else                                              % Welch
    a = var(x)/numel(x);  b = var(y)/numel(y);  se = sqrt(a + b);
    nu = (a + b)^2/(a^2/(numel(x) - 1) + b^2/(numel(y) - 1));
  end
  r.t = r.diff/se;  r.nu = nu;  r.p = 2*tprob(-abs(r.t), nu);
  r.ci = r.diff + [-1 1]*tquant(0.975, nu)*se;
  r.size = r.diff/sqrt((var(x) + var(y))/2);
  fprintf('difference %.3f [%.3f, %.3f] t %.2f nu %.1f p %.4f size %.2f\n', ...
    r.diff, r.ci, r.t, nu, r.p, r.size)
end
