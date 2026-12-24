function [U, r, th] = plategrid(g, m2, air, N, M)
% PLATEGRID  steady temperature of a disc of radius 1 with the rim g(theta)
% Laplacian of U = m2*(U - air).  U(j,i) is at th(j), r(i): M angles, N rings.
r = ((1:N) - 0.5)/N;  th = (0:M-1)*2*pi/M;  dr = 1/N;  dt = 2*pi/M;
A = zeros(N*M);  b = zeros(N*M, 1);
for i = 1:N
  in = (i - 1)*dr/(r(i)*dr^2);              % weights of the neighbor rings
  out = i*dr/(r(i)*dr^2)*(1 + (i == N));    % the rim is only half a step away
  side = 1/(r(i)*dt)^2;
  for j = 1:M
    k = (i - 1)*M + j;                      % number of the cell
    left = (i - 1)*M + mod(j - 2, M) + 1;  right = (i - 1)*M + mod(j, M) + 1;
    A(k, k) = -(in + out + 2*side + m2);
    A(k, left) = side;  A(k, right) = side;
    b(k) = -m2*air;
    if i > 1, A(k, k - M) = in; end
    if i < N, A(k, k + M) = out; else, b(k) = b(k) - out*g(th(j)); end
  end
end
U = reshape(sparse(A)\b, M, N);
end
