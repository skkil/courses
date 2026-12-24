function [x, w] = gaussrule(n)
% GAUSSRULE  nodes x and weights w of the Gauss rule on [-1, 1]
k = 1:n-1;  b = k./sqrt(4*k.^2 - 1);
[V, D] = eig(diag(b, 1) + diag(b, -1));
[x, j] = sort(diag(D));  w = 2*V(1, j)'.^2;
end
