function [s, g] = logdet(A)
% Determinant by elimination: det(A) = s*exp(g) with s = 1, -1 or 0
n = size(A, 1);  s = 1;  g = 0;
for k = 1:n
  [big, i] = max(abs(A(k:n, k)));  i = i + k - 1;
  if big == 0, s = 0; g = -Inf; return, end
  if i > k, A([k i], :) = A([i k], :);  s = -s; end
  s = s*sign(A(k, k));  g = g + log(big);
  for j = k+1:n, A(j, :) = A(j, :) - A(j, k)/A(k, k)*A(k, :); end
end
end
