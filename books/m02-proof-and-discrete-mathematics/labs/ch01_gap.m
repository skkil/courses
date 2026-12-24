% ch01_gap.m  Five short proofs: which line doesn't follow, and in which case?
[Q, P] = ndgrid([1 0]);
P = P(:)' == 1;  Q = Q(:)' == 1;            % four cases: TT, TF, FT, FF
imp = @(a, b) ~a | b;                       % a => b
n = 1:100;                                  % a hundred cases
d = @(k, m) mod(m, k) == 0;                 % k divides m
prime = @(m) m > 1 && all(mod(m, 2:floor(sqrt(m))));
proof = {[P & imp(P, Q); Q], ...
         [Q & imp(P, Q); P], ...
         [imp(P, Q); imp(~Q, ~P)], ...
         [n >= 1; arrayfun(prime, n.^2 + n + 41)], ...
         [d(12, n.^2); d(3, n.^2) & d(4, n.^2); d(3, n); d(4, n); d(12, n)]};
for j = 1:5
  [k, c] = findgap(proof{j});
  fprintf('proof %d: gap in line %d, case %d\n', j, k, c)
end
