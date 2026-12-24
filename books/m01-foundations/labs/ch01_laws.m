% ch01_laws.m  Which law is behind a table?
fit   = @(u, v) polyval(polyfit(u, v, 1), u);       % best line, at the points u
miss  = @(y, f) 100*sum(abs(f./y - 1))/numel(y);    % mean error in percent
lin   = @(x, y) miss(y, fit(x, y));
semi  = @(x, y) miss(y, exp(fit(x, log(y))));
loglg = @(x, y) miss(y, exp(fit(log(x), log(y))));

a = [0.387 0.723 1 1.52 5.20 9.57 19.17 30.18];     % distance from the Sun
T = [0.241 0.615 1 1.88 11.9 29.4 83.7 163.7];      % length of the year
t = 1:8;                                            % hours
c = [52.1 43.9 37.6 31.5 26.8 22.5 19.3 16.2];      % drug in the blood, mg/l
fprintf('misses in %%   line  exponential  power\n')
fprintf('planets     %6.1f  %8.1f  %8.1f\n', lin(a,T), semi(a,T), loglg(a,T))
fprintf('drug        %6.1f  %8.1f  %8.1f\n', lin(t,c), semi(t,c), loglg(t,c))
p = polyfit(log(a), log(T), 1);
fprintf('planets: T = %.3f a^%.3f\n', exp(p(2)), p(1))
loglog(a, T, 'o');  hold on                         % the planets as circles
loglog(a, exp(p(2))*a.^p(1), 'b')                   % the law as a blue line
