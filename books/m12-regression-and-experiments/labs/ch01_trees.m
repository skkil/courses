% 1. 31 cherry trees, in cm, m and liters
A = load('trees.txt');  o = ones(31, 1);
D = 2.54*A(:,1);  H = 0.3048*A(:,2);  V = 28.3168*A(:,3);
disp('constant, height'),            lm([o H], V);
disp('constant, diameter, height'),  lm([o D H], V);
rH = lm([o D], H);  rV = lm([o D], V);         % what the diameter leaves over
fprintf('slope of the leftovers: %.4f\n', (rH.res'*rV.res)/(rH.res'*rH.res))
% 2. what is wrong with it, and logarithms
checkfit([o D H], V)
disp('logarithms'),  lm([o log(D) log(H)], log(V));
m = lm([o log(D) log(H)], log(V));
nested(lm(o, log(V) - 2*log(D) - log(H)), m);  % exponents 2 and 1?
fprintf('40 cm, 25 m: %.0f, mean %.0f to %.0f, one tree %.0f to %.0f liters\n', ...
  exp(lmpred(m, [1 log(40) log(25)])))
% 3. lines through 100 values whose errors depend on the error before
rng(1);  N = 20000;  x = (1:100)' - 50.5;  X = [ones(100, 1) x];
E = randn(100, N);
for i = 2:100, E(i,:) = 0.6*E(i-1,:) + 0.8*E(i,:); end
b = X\E;  s = sqrt(sum((E - X*b).^2)/98);
hit = abs(b) < tquant(0.975, 98)*sqrt(diag(inv(X'*X)))*s;    % the truth is 0
fprintf('95%% intervals that hit: constant %.3f, slope %.3f\n', mean(hit, 2))
