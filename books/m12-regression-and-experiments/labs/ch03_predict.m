rng(1)
% 1. the seals: damage or not, and the temperature of the joint (degrees F)
T = [53 57 58 63 66 67 67 67 68 69 70 70 70 70 72 73 75 75 76 76 78 79 81]';
y = [ 1  1  1  1  0  0  0  0  0  0  1  0  1  0  0  0  0  1  0  0  0  0  0]';
r = glmfit2([ones(23, 1), T], y, 'binomial');
fprintf('log odds %.2f %+.3f T, SE %.3f, deviance %.1f\n', r.b, r.se(2), r.D)
% 2. thirty noisy points: which degree, which penalty?
f = @(x) 3*exp(-2*x).*sin(9*x);  x = ((1:30)' - 0.5)/30;  y = f(x) + 0.5*randn(30, 1);
P = @(x, d) (2*x - 1).^(1:d);  xn = rand(1e5, 1);  yn = f(xn) + 0.5*randn(1e5, 1);
mse = @(x, y, b) mean((y - [0*x + 1, P(x, numel(b) - 1)]*b).^2);
fprintf('degree  same data  ten folds  new data\n')
for d = [1 3 5 6 8 15]
  c = cvridge(P(x, d), y, 0, 10);
  fprintf('%4d %11.3f %10.3f %9.3f\n', d, mse(x, y, c.b), c.err, mse(xn, yn, c.b))
end
c = cvridge(P(x, 15), y, 10.^(-4:0.5:2), 10);
fprintf('ridge  %8.3f %10.3f %9.3f  (lambda %.2g, %.1f effective parameters)\n', ...
  mse(x, y, c.b), min(c.err), mse(xn, yn, c.b), c.lambda, c.df)
% 3. pure noise: 1000 useless predictors, 50 values, keep the best five
X = randn(50, 1000);  y = randn(50, 1);  E = zeros(50, 2);  J = pick(X, y, 5);
for i = 1:50
  in = [1:i-1, i+1:50];  K = pick(X(in,:), y(in), 5);
  E(i,1) = y(i) - [1, X(i,J)]*ridgefit(X(in,J), y(in), 0);
  E(i,2) = y(i) - [1, X(i,K)]*ridgefit(X(in,K), y(in), 0);
end
fprintf('noise, variance %.2f: chosen first %.2f, inside %.2f\n', var(y), mean(E.^2))
