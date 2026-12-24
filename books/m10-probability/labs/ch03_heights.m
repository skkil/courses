% 100,000 invented pairs: father X(1,:), daughter X(2,:), in cm
rng(1);  n = 100000;
m = [172; 162];  S = 49*[1 0.5; 0.5 1];  L = chol(S, 'lower');
X = m + L*randn(2, n);
r2 = sum((L\(X - m)).^2);              % |z|^2 for every point
fprintf('inside: %.3f and %.3f\n', mean(r2 < 2*log(2)), mean(r2 < 2*log(20)))
fprintf('father  pairs    mean  theory   std  theory\n')
for f = 158:7:186
  d = X(2, abs(X(1,:) - f) < 0.5);     % daughters of these fathers
  [c, C] = condnormal(m, S, 1, f);
  fprintf('%5d %6d  %6.1f  %6.1f  %4.2f  %5.2f\n', ...
    f, numel(d), mean(d), c, std(d), sqrt(C))
end
