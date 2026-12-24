function J = jac(f, x)
% numerical Jacobian matrix of f at the column x: J(i, j) = df_i/dx_j
h = 1e-5;  J = [];
for j = 1:numel(x)
  e = zeros(size(x));  e(j) = h;           % a step in one variable
  J(:, j) = (f(x + e) - f(x - e))/(2*h);
end
end
