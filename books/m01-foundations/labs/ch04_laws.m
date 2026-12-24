% ch04_laws.m  The number e, and the law behind a table
for k = [2 4 8 12 15 16]
  n = 10^k;
  fprintf('n = 1e%02d   (1 + 1/n)^n = %.6f\n', k, (1 + 1/n)^n)
end
fit    = @(u, v) polyval(polyfit(u, v, 1), u);       % best line, at the points u
misfit = @(y, f) 100*sum(abs(f./y - 1))/numel(y);    % mean error in percent
lin    = @(x, y) misfit(y, fit(x, y));
semi   = @(x, y) misfit(y, exp(fit(x, log(y))));
loglg  = @(x, y) misfit(y, exp(fit(log(x), log(y))));

a = [0.387 0.723 1 1.52 5.20 9.57 19.17 30.18];      % distance from the Sun
T = [0.241 0.615 1 1.88 11.9 29.4 83.7 163.7];       % length of the year
t = 1:8;                                             % hours
c = [52.1 43.9 37.6 31.5 26.8 22.5 19.3 16.2];       % drug in the blood, mg/l
d = [2 5 8 12 20 30];                                % kilometers
f = [6.9 11.6 16.0 22.2 34.1 49.3];                  % taxi fare, dollars
fprintf('misfit in %%  linear  semilog  log-log\n')
fprintf('planets     %7.1f %7.1f  %7.1f\n', lin(a,T), semi(a,T), loglg(a,T))
fprintf('drug        %7.1f %7.1f  %7.1f\n', lin(t,c), semi(t,c), loglg(t,c))
fprintf('taxi        %7.1f %7.1f  %7.1f\n', lin(d,f), semi(d,f), loglg(d,f))
p = polyfit(log(a), log(T), 1);
fprintf('planets: T = %.3f a^%.3f\n', exp(p(2)), p(1))
loglog(a, T, 'o')
