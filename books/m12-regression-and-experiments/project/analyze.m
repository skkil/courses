% Helicopters: effects, checks, choice, prediction. Reads drops.txt.
D = load('drops.txt');  t = D(:,6);  A = zeros(16, 5);
for c = 1:16                                   % one row for each copy
  i = D(:,5) == c;  A(c,:) = [D(find(i, 1), 1:4), mean(t(i))];
end
y = A(:,5);  X = helicols(A(:,1:3), A(:,4));  r = lm(X, y);
name = {'L ', 'B ', 'C ', 'LB', 'LC', 'BC'};
fprintf('effect (s)   95%% interval\n')
for j = 3:8
  fprintf('%s  %6.3f   %6.3f to %6.3f\n', name{j-2}, 2*r.b(j), 2*r.ci(j,:))
end
fprintf('second day %.3f, s = %.3f with %d degrees of freedom\n', 2*r.b(2), r.s, r.nu)
f = X(:,3:5);  r3 = lm([X, prod(f, 2)], y);     % all three together?
fprintf('LBC: %.3f, p = %.2f\n', 2*r3.b(9), r3.p(9))
w = lm(helicols(D(:,1:3), D(:,4)), t);          % wrong: 32 drops as 32 repeats
fprintf('SE of an effect: %.3f from 16 copies, %.3f from 32 drops\n', 2*r.se(3), 2*w.se(3))
rl = lm(X, log(y));                            % the same on the log scale
fprintf('t values, seconds:'), fprintf(' %5.1f', r.t(3:8))
fprintf('\nt values, log:    '), fprintf(' %5.1f', rl.t(3:8))
% pictures: residuals against fit and against the order of the drops
e = zeros(32, 1);
for c = 1:16, i = D(:,5) == c;  e(i) = t(i) - r.fit(c); end
subplot(1, 2, 1), plot(r.fit, r.res, 'o'), xlabel('fitted (s)'), ylabel('residual (s)')
subplot(1, 2, 2), plot(1:32, e, 'o'), xlabel('drop'), ylabel('drop minus fit (s)')
print('residuals.png', '-dpng', '-r150')
% the eight kinds on the second day, and the best one
K = [8 2 0; 12 2 0; 8 4 0; 12 4 0; 8 2 1; 12 2 1; 8 4 1; 12 4 1];
P = lmpred(r, helicols(K, 2*ones(8, 1)));  [~, k] = max(P(:,1));
fprintf('\n L  B clip   fit    a new copy\n')
fprintf('%2d  %d  %d   %.2f   %.2f to %.2f\n', [K, P(:,[1 4 5])]')
