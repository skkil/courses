% ch03_count.m  Count by a list, by steps and by multiplying
k = (0:6^4 - 1)';                             % a number for every word of length 4
W = [mod(floor(k/216), 6), mod(floor(k/36), 6), mod(floor(k/6), 6), mod(k, 6)];
good = any(W <= 1, 2) & any(W == 2 | W == 3, 2) & any(W >= 4, 2);
fprintf('words: %d by list, %d by formula\n', sum(good), 6^4 - 3*4^4 + 3*2^4)
[a, r, c] = linrec(1, 1, 1, 1, 20);           % a_n = a_(n-1) + a_(n-2)
fprintf('tilings: %d by steps, %.6f by roots\n', a(21), c(1)*r(1)^20 + c(2)*r(2)^20)
ways = [1, zeros(1, 100)];                    % without coins: one way to pay 0 cents
for coin = [1 5 10 25 50]
  f = zeros(1, 101);  f(1:coin:101) = 1;      % 1 + x^coin + x^(2*coin) + ...
  ways = conv(ways, f);  ways = ways(1:101);  % multiply, keep the powers 0 to 100
end
fprintf('10 cents: %d ways, 1 dollar: %d ways\n', ways(11), ways(101))
