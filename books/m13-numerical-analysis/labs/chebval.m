function p = chebval(c, a, b, x)
% CHEBVAL  the sum of c(k+1)*T_k at the points x of [a, b]
s = (2*x - a - b)/(b - a);  u = 0*s;  v = u;
for k = numel(c):-1:2
  w = 2*s.*u - v + c(k);  v = u;  u = w;            % from the last term down
end
p = s.*u - v + c(1);
end
