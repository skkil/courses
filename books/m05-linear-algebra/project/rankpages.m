function [r, change] = rankpages(S, d, tol)
% RANKPAGES  follow a link with probability d, else jump to any page
n = size(S, 1);  r = ones(n, 1)/n;  change = [];
while isempty(change) || change(end)*d/(1 - d) > tol
  new = d*(S*r) + (1 - d)/n;
  change(end+1) = sum(abs(new - r));
  r = new;
end
end
