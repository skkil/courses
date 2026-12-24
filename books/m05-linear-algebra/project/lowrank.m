function [L, R, k, saved, err] = lowrank(A, tol)
% LOWRANK  L*R' has the smallest rank k with a relative error err <= tol
[U, S, V] = svd(A, 'econ');  s = diag(S);  [m, n] = size(A);
rest = sqrt([flipud(cumsum(flipud(s.^2))); 0])/norm(s);   % rest(k+1): k terms
k = find(rest <= tol, 1) - 1;  err = rest(k+1);
L = U(:,1:k)*S(1:k,1:k);  R = V(:,1:k);
saved = 1 - k*(m + n + 1)/(m*n);         % share of the numbers you don't store
end
