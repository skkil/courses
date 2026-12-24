function [t, x, v] = stepforce(F, m, x0, v0, T, n)
% STEPFORCE  m*x'' = F(t, x, v) from x0, v0 in n steps up to the time T
% x0 and v0 are numbers, or rows such as [0 0]; one row of x and v per time
h = T/n;  t = (0:n)'*h;
x = zeros(n+1, numel(x0));  x(1,:) = x0;  v = 0*x;  v(1,:) = v0;
for i = 1:n
  a = F(t(i), x(i,:), v(i,:))/m;            % Newton's second law
  v(i+1,:) = v(i,:) + a*h;                  % a changes the velocity
  x(i+1,:) = x(i,:) + v(i+1,:)*h;           % the new velocity moves the body
end
end
