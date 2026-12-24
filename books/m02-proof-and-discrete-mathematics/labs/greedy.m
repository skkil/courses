function col = greedy(A, order)
% GREEDY  gives each vertex the smallest color that no neighbor has yet
n = size(A, 1);  col = zeros(1, n);
for v = order
  used = col(A(v,:) == 1);                    % colors of the neighbors
  col(v) = min(setdiff(1:n, used));           % the smallest number not used
end
end
