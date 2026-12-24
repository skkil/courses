s = double(lower(fileread('prose.txt'))) - 96;      % a = 1, ..., z = 26
s(s < 1 | s > 26) = 27;                             % all other signs: a gap
s(s == 27 & [false, s(1:end-1) == 27]) = [];        % one gap in place of several
s = [s s(1)];                                       % close the circle
C = accumarray([s(1:end-1)' s(2:end)'], 1, [27 27]);
P = C./sum(C, 2);  c = chain(P);  abc = ['a':'z' '_'];
fprintf('u after q %.2f, h after t %.2f\n', P(17,21), P(20,8))
[~, i] = sort(c.v, 'descend');
fprintf('%s %.3f  ', [double(abc(i(1:6))); c.v(i(1:6))])
x = zeros(1, 27);  x(17) = 1;                       % start with the letter q
for n = 1:12
  x = x*P;  d(n) = sum(abs(x - c.v));
end
fprintf('\ndistance'), fprintf(' %.1e', d(2:2:12))
fprintf('\nlast factor %.3f, second eigenvalue %.3f\n', d(12)/d(11), c.rate)
rng(2);  w = 27;
for n = 1:65                                        % a walk along the arrows
  w(n+1) = 1 + sum(rand > cumsum(P(w(n), 1:26)));
end
disp(abc(w))
