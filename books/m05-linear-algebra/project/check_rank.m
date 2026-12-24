% check_rank.m  a web with known ranks, then ten pages, and how fast the ranking settles
r = rankpages(linkmatrix([1 1 2 3 4], [2 3 3 1 3], 4), 0.85, 1e-9);
fprintf('four pages of Chapter 3: %.3f %.3f %.3f %.3f\n', r)
[from, to, names] = ourweb();
n = 10;  d = 0.85;
S = linkmatrix(from, to, n);
[r, change] = rankpages(S, d, 1e-9);
G = d*S + (1 - d)/n;                        % the whole Markov matrix
[V, D] = eig(G);
[~, order] = sort(abs(diag(D)), 'descend');
v = V(:,order(1));  v = real(v/sum(v));     % eigenvector for 1, scaled to the sum 1
fprintf('ranks add to 1: error %.0e, against eig: %.0e\n', abs(sum(r) - 1), max(abs(r - v)))
[~, place] = sort(r, 'descend');
for p = place'
  fprintf('%-9s %.4f  links to it: %d\n', names{p}, r(p), sum(to == p))
end
fprintf('%d steps, last factor %.4f, ', numel(change), change(end)/change(end-1))
fprintf('second eigenvalue %.4f\n', abs(D(order(2),order(2))))
