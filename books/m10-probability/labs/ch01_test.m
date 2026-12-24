% ch01_test.m  Shared birthdays and a medical test, by formula and by chance
rng(2)
exact = 1 - cumprod((366 - (1:60))/365);        % shared birthday for 1 to 60 people
fprintf('people  exact   simulated\n')
for n = [10 23 41]
  B = sort(randi(365, 1e5, n), 2);              % 100,000 rooms, one in each row
  hit = any(diff(B, 1, 2) == 0, 2);             % two neighbors in the list are equal
  fprintf('%4d   %6.4f   %6.4f\n', n, exact(n), mean(hit))
end
N = 1e6;
fprintf('ill     exact   simulated\n')
for prior = [0.001 0.01 0.1 0.5]
  ill = rand(N, 1) < prior;
  pos = rand(N, 1) < 0.99*ill + 0.01*~ill;      % the test is right in 99 percent
  fprintf('%5.3f  %6.4f   %6.4f\n', prior, updateodds(prior, 99), mean(ill(pos)))
end
