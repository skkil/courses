function [u, x, lam] = heatrod(f, L, a, t, ends)
% Temperature above the surroundings in a rod on [0, L], start f(x), at the
% times in the list t: u(:,j) belongs to t(j), x are the places.
% ends = [g0 gL]: Inf means u = 0, 0 insulated, a number g = h/k exchange.
N = 400;  d = L/N;  x = ((1:N)' - 0.5)*d;       % middles of N short pieces
A = 2*eye(N) - diag(ones(N-1, 1), 1) - diag(ones(N-1, 1), -1);
A(1, 1) = 3 - 2/(1 + ends(1)*d/2);
A(N, N) = 3 - 2/(1 + ends(2)*d/2);
[X, D] = eig(A/d^2);  lam = diag(D);            % modes and eigenvalues
b = X'*(f(x).*ones(N, 1));                      % the start as a sum of modes
u = zeros(N, numel(t));
for j = 1:numel(t)
    u(:, j) = X*(b.*exp(-a*lam*t(j)));          % each mode fades by itself
end
end
