function q = holm(p)
% Holm's adjusted p-values: reject where q <= alpha
  m = numel(p);  [s, i] = sort(p(:));  q = zeros(size(p));
  q(i) = min(1, cummax((m:-1:1)'.*s));
end
