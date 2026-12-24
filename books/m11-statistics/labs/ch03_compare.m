% 1. ten patients, two drugs: hours of sleep gained (Student 1908)
x = [0.7 -1.6 -0.2 -1.2 -0.1 3.4 3.7 0.8 0.0 2.0];
y = [1.9  0.8  1.1  0.1 -0.1 4.4 5.5 1.6 4.6 3.4];
twogroup(x, y, true);  twogroup(x, y, false);
% 2. no difference at all: how often do the pooled and Welch's test say p < 0.05?
rng(1);  N = 20000;
fprintf('\n n1  n2  sd1 sd2   pooled   Welch\n')
for c = [20 20 1 3; 10 40 1 1; 10 40 1 3; 10 40 3 1]'
  n1 = c(1);  n2 = c(2);
  X = c(3)*randn(n1, N);  Y = c(4)*randn(n2, N);      % one experiment in each column
  a = var(X)/n1;  b = var(Y)/n2;  D = mean(Y) - mean(X);
  sp2 = ((n1-1)*var(X) + (n2-1)*var(Y))/(n1 + n2 - 2);
  pp = 2*tprob(-abs(D./sqrt(sp2*(1/n1 + 1/n2))), n1 + n2 - 2);
  nu = (a + b).^2./(a.^2/(n1-1) + b.^2/(n2-1));
  pw = 2*tprob(-abs(D./sqrt(a + b)), nu);
  fprintf('%3d %3d  %3d %3d   %.3f    %.3f\n', c, mean(pp < 0.05), mean(pw < 0.05))
end
% 3. seedlings: 7 of 8 survive with the new soil, 2 of 8 with the old
table2(7, 1, 2, 6);
