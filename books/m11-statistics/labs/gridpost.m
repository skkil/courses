function r = gridpost(loglik, logprior, grid)
% Posterior on an evenly spaced grid, from the logarithms of likelihood and
% prior (functions of the grid): weights, mean, 95% interval, 10000 draws.
  L = loglik(grid) + logprior(grid);
  r.w = exp(L - max(L));  r.w = r.w/sum(r.w);     % no overflow, no underflow
  F = cumsum(r.w);  r.mean = sum(grid.*r.w);
  r.ci = [grid(find(F >= 0.025, 1)), grid(find(F >= 0.975, 1))];
  u = sort(rand(1, 10000));  r.draws = zeros(1, 10000);  k = 1;
  for i = 1:10000                                 % the inverse method
    while F(k) < u(i) && k < numel(F), k = k + 1; end
    r.draws(i) = grid(k);
  end
end
