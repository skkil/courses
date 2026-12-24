function [A, q, x, y, w] = board(n)
% BOARD  100 mm x 60 mm circuit board, cells of 5/n mm, v = rise above the air (K)
% A*v = q: heat out of each cell (W) = heat made in it.  w = heat capacity (J/K)
k = 15;  d = 1.6e-3;  h = 10;  C = 2e6;          % W/(m K), m, W/(m^2 K), J/(m^3 K)
g = 0.005/n;  nx = 20*n;  ny = 12*n;              % size and numbers of the cells
x = ((1:nx) - 0.5)*g*1000;  y = ((1:ny) - 0.5)*g*1000;       % middles in mm
B = @(m) spdiags([-ones(m, 1), [1; 2*ones(m-2, 1); 1], -ones(m, 1)], -1:1, m, m);
A = k*d*(kron(speye(ny), B(nx)) + kron(B(ny), speye(nx))) + 2*h*g^2*speye(nx*ny);
S = [15 35 20 40 3.0; 60 70 35 45 1.2; 75 85 10 20 0.8];     % x1 x2 y1 y2 (mm), W
[X, Y] = meshgrid(x, y);  Q = zeros(ny, nx);
for i = 1:3
  in = X > S(i, 1) & X < S(i, 2) & Y > S(i, 3) & Y < S(i, 4);
  Q(in) = S(i, 5)/sum(in(:));
end
Q = Q';  q = Q(:);  w = C*d*g^2;
end
