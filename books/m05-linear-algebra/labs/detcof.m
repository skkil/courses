function d = detcof(A)
% Determinant by expansion along the first column (slow)
n = size(A, 1);
if n == 1, d = A; return, end
d = 0;
for i = 1:n
  d = d + (-1)^(i+1)*A(i, 1)*detcof(A([1:i-1, i+1:n], 2:n));
end
end
