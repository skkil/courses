% ch05_graph.m  components of a graph, and two orders for coloring
E = [1 2; 2 3; 3 4; 4 1; 5 6; 6 7; 7 5; 8 9];
A = zeros(9);
for k = 1:size(E, 1)
  A(E(k,1), E(k,2)) = 1;  A(E(k,2), E(k,1)) = 1;
end
[c, d, ok] = spread(A);
fprintf('component  ');  fprintf('%d ', c);  fprintf('\n')
fprintf('distance   ');  fprintf('%d ', d);  fprintf('\n')
fprintf('bipartite: %d\n', ok)
J = ones(5) - eye(5);                         % zeros only on the diagonal
B = [zeros(5), J; J, zeros(5)];               % left 1 to 5, right 6 to 10
fprintf('left, then right: %d colors\n', max(greedy(B, 1:10)))
fprintf('pair after pair:  %d colors\n', max(greedy(B, [1 6 2 7 3 8 4 9 5 10])))
