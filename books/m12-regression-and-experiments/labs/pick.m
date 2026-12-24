function j = pick(X, y, m)
% the m columns of X that are most correlated with y
  Z = (X - mean(X))./std(X);
  [~, k] = sort(-abs((y - mean(y))'*Z));  j = k(1:m);
end
