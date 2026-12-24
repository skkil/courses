% simpairs.m  Customers arrive in pairs: exact wait and simulated wait.
[a, b] = fitlog('counterlog.txt');
rng(1);  n = 1e6;                                   % same number of customers per second
G = floor(log(rand(n/2, 1))/log(1 - a/2)) + 1;      % gap after each pair
S = floor(log(rand(n, 1))/log(1 - b)) + 1;
gap = zeros(n, 1);  gap(2:2:n) = G;                 % no gap inside a pair
x = cumsum([0; S(1:n-1) - gap(1:n-1)]);
w = mean(reshape(x - cummin(x), n/100, 100));
L = a*(3 - 2*a)/(2*(b - a));
fprintf('exact %.1f s, simulated %.1f +- %.1f s\n', L/a - 1/b, mean(w), 1.96*std(w)/10)
