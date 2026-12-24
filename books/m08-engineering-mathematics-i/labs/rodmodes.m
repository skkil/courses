function [lambda, Y, x] = rodmodes(L, w, ends, n)
% First n eigenvalues of -y'' = lambda*w(x)*y on [0, L], shapes in Y(:,k).
% ends(1) for x = 0, ends(2) for x = L: 1 means y = 0, 0 means y' = 0.
N = 400;  h = L/N;  x = ((1:N)' - 0.5)*h;       % middles of N short pieces
A = 2*eye(N) - diag(ones(N-1, 1), 1) - diag(ones(N-1, 1), -1);
A(1, 1) = 1 + 2*ends(1);                        % fixed 3, free 1
A(N, N) = 1 + 2*ends(2);
r = 1./sqrt(w(x).*ones(N, 1));                  % y = r.*v, w positive inside
[V, D] = eig((r*r').*A/h^2);
[lambda, k] = sort(diag(D));
lambda = lambda(1:n);
Y = V(:, k(1:n)).*(r*ones(1, n));
Y = Y./(ones(N, 1)*max(abs(Y)));                % largest value 1
end
