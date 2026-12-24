function [est, se] = simqueue(a, b, n, batches)
% Simulates n customers one after the other and cuts the run into batches.
% est, se: mean gap, mean number present, mean wait, and their standard errors.
  G = floor(log(rand(n, 1))/log(1 - a)) + 1;    % gap after customer k
  S = floor(log(rand(n, 1))/log(1 - b)) + 1;    % service of customer k
  x = cumsum([0; S(1:n-1) - G(1:n-1)]);
  w = x - cummin(x);                            % wait: height above the lowest point
  m = n/batches;
  G = reshape(G, m, batches);                   % one batch in each column
  in = reshape(w + S, m, batches);              % seconds in the shop
  w = reshape(w, m, batches);
  y = [mean(G); sum(in)./sum(G); mean(w)];      % one row for each quantity
  est = mean(y, 2);  se = std(y, 0, 2)/sqrt(batches);
end
