% ch03_plate.m  One plate, four solvers, and a fit that goes wrong
n = 50;  h = 1/(n + 1);  e = ones(n, 1);
T = spdiags([-e 2*e -e], -1:1, n, n);          % 2 on the diagonal, -1 beside it
A = kron(speye(n), T) + kron(T, speye(n));     % 4, and -1 for each neighbor
b = h^2*ones(n^2, 1);  x = A\b;
fprintf('%d unknowns, %d nonzeros, largest u = %.6f\n', n^2, nnz(A), max(x))
M = {4*speye(n^2), tril(A)};  name = {'Jacobi', 'Gauss-Seidel'};
for j = 1:2
  y = 0*b;  r = b;  k = 0;
  while norm(r) > 1e-8*norm(b)
    y = y + M{j}\r;  r = b - A*y;  k = k + 1;
  end
  fprintf('%-20s %5d steps, error %.0e\n', name{j}, k, max(abs(y - x)))
end
[y, res] = cgsolve(A, b, 1e-8);
fprintf('conjugate gradients  %5d steps, error %.0e\n', numel(res), max(abs(y - x)))
F = full(A);  tic,  F\b;  t1 = toc;  tic,  A\b;  t2 = toc;
fprintf('backslash: %.3f s full, %.3f s sparse\n', t1, t2)
t = (0:49)'/49;  B = t.^(0:12);  c = B*ones(13, 1);   % all coefficients are 1
fprintf('condition: B %.1e, B''*B %.1e\n', cond(B), cond(B'*B))
z = (B'*B)\(B'*c);  w = qrfit(B, c);
fprintf('worst coefficient: normal equations %.0f, reflections %.0e\n', ...
        max(abs(z - 1)), max(abs(w - 1)))
