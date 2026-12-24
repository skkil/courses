% ch02_jib.m  Bar forces of the jib (m, kN), then a square without a diagonal
X = [0 0; 2 0; 4 0; 6 0; 0 1.5; 2 1.5; 4 1.5];               % joints L0..L3, U0..U2
B = [1 2; 2 3; 3 4; 5 6; 6 7; 5 2; 6 3; 7 4; 2 6; 3 7];
S = [1 1 0; 1 0 1; 5 1 0; 5 0 1];                            % two pins at the wall
P = zeros(7, 2);  P(4,:) = [0 -60];
[N, R] = truss(X, B, S, P);  fprintf('%g ', round(N')),  fprintf('kN\n')
fprintf('reactions balance the load: %d\n', norm(sum(S(:,2:3).*R) + sum(P)) < 1e-10)
for k = 1:size(B, 1)                                         % red: tension
  c = 'b';  if N(k) > 0,  c = 'r';  end
  plot(X(B(k,:),1), X(B(k,:),2), c, 'LineWidth', 1 + abs(N(k))/60),  hold on
end,  axis equal
Q = [0 0; 1 0; 1 1; 0 1];  E = [1 2; 2 3; 3 4; 4 1];
[N, R, free] = truss(Q, E, [1 1 0; 1 0 1; 2 0 1], zeros(4, 2));
disp(round(reshape(free/free(5), 2, 4)'))                    % one row for each joint
