% 1. four estimates of N = 100 from n = 4 serial numbers, 10,000 times
rng(1);  N = 100;  n = 4;  runs = 10000;
[~, P] = sort(rand(runs, N), 2);                 % a random order in each row
X = P(:, 1:n);  M = max(X, [], 2);  m = min(X, [], 2);
T = [2*mean(X, 2) - 1, M, M + m - 1, M*(n + 1)/n - 1];
name = {'2*mean - 1', 'max', 'max + min - 1', 'max*(n+1)/n - 1'};
fprintf('%-16s   bias  spread    RMSE\n', '')
for k = 1:4
  d = T(:, k) - N;
  fprintf('%-16s %6.1f  %6.1f  %6.1f\n', name{k}, mean(d), std(d), sqrt(mean(d.^2)))
end
% 2. a gamma law for the 40 calls. u holds the logarithms of k and lambda
nll = @(u, x) sum(gammaln(exp(u(1))) - exp(u(1))*u(2) ...
  - (exp(u(1)) - 1)*log(x) + exp(u(2))*x);
x = load('calls.txt');  start = log([mean(x)^2/var(x); mean(x)/var(x)]);
[u, su] = mle(@(u) nll(u, x), start);
est = exp(u);                                    % and by the delta method:
fprintf('k      %.3f +- %.3f\nlambda %.3f +- %.3f\n', [est est.*su]')
