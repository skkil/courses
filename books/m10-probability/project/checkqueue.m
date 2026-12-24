% checkqueue.m  20 runs of a million customers each: how often do the bars hold?
[a, b] = fitlog('counterlog.txt');
[L, wait] = exactqueue(a, b);
exact = [1/a; L; wait];
rng(1);  hits = zeros(3, 1);
for r = 1:20
  [est, se] = simqueue(a, b, 1e6, 100);
  if r == 1
    fprintf('            exact    first run\n')
    name = {'gap', 'present', 'wait'};
    for i = 1:3
      fprintf('%-8s %8.3f  %8.3f +- %.3f\n', name{i}, exact(i), est(i), 1.96*se(i))
    end
  end
  hits = hits + (abs(est - exact) <= 1.96*se);
end
fprintf('bars that hold in 20 runs: %d, %d, %d\n', hits)
