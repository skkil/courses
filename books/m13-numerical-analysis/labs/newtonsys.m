function [x, steps] = newtonsys(F, J, x)
% NEWTONSYS  solves F(x) = 0 for a column x; J(x) is the Jacobian matrix
% steps holds the lengths |s| of the steps; a step that makes |F| larger is halved
steps = [];
for k = 1:50
  y = F(x);  s = -J(x)\y;  t = 1;
  while ~(norm(F(x + t*s)) <= norm(y)) && t > 1e-6,  t = t/2;  end
  x = x + t*s;  steps(end+1) = t*norm(s);
  if steps(end) <= 1e-12*(1 + norm(x)),  return,  end
end
warning('newtonsys: no solution after 50 steps')
end
