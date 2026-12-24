% ch04_inside.m  Find a hidden spring from the walls and from the cells
n = 20;                                       % a box of 20 x 20 x 20 cells
A = rand(n, n+1, n+1);  B = rand(n+1, n, n+1);  C = rand(n+1, n+1, n);
U = diff(C, 1, 2) - diff(B, 1, 3);            % flow through the walls facing x
V = diff(A, 1, 3) - diff(C, 1, 1);            % facing y
W = diff(B, 1, 1) - diff(A, 1, 2);            % facing z, all in L/s
U(8:end, 13, 5) = U(8:end, 13, 5) + 0.37;     % a spring in cell (7, 13, 5)
D = diff(U, 1, 1) + diff(V, 1, 2) + diff(W, 1, 3);      % outflow of each cell
walls = sum(sum(U(end,:,:) - U(1,:,:))) + sum(sum(V(:,end,:) - V(:,1,:))) ...
      + sum(sum(W(:,:,end) - W(:,:,1)));
fprintf('outer walls: %.6f L/s, all %d cells: %.6f L/s\n', walls, numel(D), sum(D(:)))
[s, k] = max(D(:));  [i, j, l] = ind2sub(size(D), k);
fprintf('spring in cell (%d, %d, %d): %.6f L/s\n', i, j, l, s)
D(k) = 0;  fprintf('all other cells below 1e-10: %d\n', max(abs(D(:))) < 1e-10)
