function Q = gs(A)
% GS  Gram-Schmidt: orthonormal columns with the same spans as those of A
Q = A;
for k = 1:size(A, 2)
  u = A(:,k);
  for j = 1:k-1
    u = u - dot(Q(:,j), A(:,k))*Q(:,j);   % take away the part along q_j
  end
  Q(:,k) = u/norm(u);
end
end
