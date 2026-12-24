function p = permtest(x, y, stat)
% Permutation test: how often does a random division of all the values into
% groups of the same sizes give |stat(x, y)| as large as the real one?
  z = [x(:); y(:)];  n = numel(x);  B = 9999;
  s0 = abs(stat(z(1:n), z(n+1:end)));  hit = 0;
  for b = 1:B
    u = z(randperm(numel(z)));
    hit = hit + (abs(stat(u(1:n), u(n+1:end))) >= s0*(1 - 1e-12));
  end
  p = (hit + 1)/(B + 1);                  % the real division counts as well
end
