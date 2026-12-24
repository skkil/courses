% ch02_bus.m  How long does a passenger wait who comes at a random time?
rng(1)
x = simlaw(@(u) -10*log(1 - u), 1e5);              % exponential gaps, mean 10
N = 1e5;  name = {'fixed', 'uniform', 'exponential'};
Finv = {@(u) 10 + 0*u, @(u) 20*u, @(u) -10*log(1 - u)};
fprintf('gaps         mean gap  gap met  mean wait  formula\n')
for k = 1:3
  G = Finv{k}(rand(N, 1));
  T = [0; cumsum(G)];                              % the times of the buses
  v = T(end)*rand(N, 1);                           % the times of the passengers
  next = interp1(T, T, v, 'next');
  last = interp1(T, T, v, 'previous');
  fprintf('%-12s %7.2f  %7.2f  %8.2f  %8.2f\n', name{k}, mean(G), ...
    mean(next - last), mean(next - v), mean(G.^2)/(2*mean(G)))
end
