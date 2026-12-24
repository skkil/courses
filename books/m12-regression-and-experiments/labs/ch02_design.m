% 1. three ovens, weight lost by three loaves each (grams)
oneway([18 20 22 24 26 28 19 21 23], [1 1 1 2 2 2 3 3 3], [-1/2 1 -1/2]);
% 2. the peas: six blocks, three factors, their interactions (pounds per plot)
A = load('peas.txt');  F = 2*A(:,2:4) - 1;  y = A(:,5);     % levels -1 and 1
I = [F(:,1).*F(:,2), F(:,1).*F(:,3), F(:,2).*F(:,3)];
B = double(A(:,1) == 2:6);                                  % indicators of blocks
r = lm([ones(24, 1) F I B], y);  r0 = lm([ones(24, 1) F I], y);
fprintf('effects of N, P, K, NP, NK, PK:'), fprintf(' %.2f', 2*r.b(2:7))
half = @(r) 2*r.se(2)*tquant(0.975, r.nu);
fprintf('\n95%% intervals: +- %.2f with blocks, +- %.2f without\n', half(r), half(r0))
nested(r0, r);                                              % do the blocks matter?
% 3. six groups that are all alike: how often is some pair "significant"?
rng(1);  Y = randn(5, 6, 20000);  m = squeeze(mean(Y));  v = squeeze(mean(var(Y)));
t = (max(m) - min(m))./sqrt(2/5*v');                        % the largest of 15
fprintf('t tests %.3f, Tukey %.3f\n', mean(t > tquant(0.975, 24)), ...
  mean(t > tukeyq(0.95, 6, 24)/sqrt(2)))
% 4. four factors in eight runs
X = design2(4, {'D=ABC'})
