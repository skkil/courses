function [R, p] = reduce(A)
[m, n] = size(A);  R = A;  p = [];
tol = max(m, n)*eps*max(abs(A(:)));
for j = 1:n
  i = numel(p) + 1;  if i > m, break, end
  [big, k] = max(abs(R(i:m, j)));  k = k+i-1;
  if big <= tol, R(i:m, j) = 0; continue, end
  R([i k], :) = R([k i], :);
  R(i, :) = R(i, :)/R(i, j);
  for k = [1:i-1, i+1:m]
    R(k, :) = R(k, :) - R(k, j)*R(i, :);
  end
  p = [p, j];
end
end
