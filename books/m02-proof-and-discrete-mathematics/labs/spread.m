function [c, d, ok] = spread(A)
% SPREAD  components and distances of the graph with the 0-1 matrix A
% c: number of the component,  d: distance from its first vertex,  ok: bipartite?
n = size(A, 1);  c = zeros(1, n);  d = zeros(1, n);  k = 0;
for s = 1:n
  if c(s) == 0
    k = k + 1;  c(s) = k;  front = s;  dist = 0;
    while ~isempty(front)
      dist = dist + 1;
      front = find(any(A(front,:), 1) & c == 0);      % neighbors without a mark
      c(front) = k;  d(front) = dist;
    end
  end
end
[i, j] = find(A);
ok = all(mod(d(i) + d(j), 2) == 1);           % one end even, one odd
end
