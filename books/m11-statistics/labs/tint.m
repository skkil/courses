function c = tint(x, level)
% interval for the mean of normal data, for example level = 0.95
  n = numel(x);
  c = mean(x) + [-1 1]*tquant((1 + level)/2, n - 1)*std(x)/sqrt(n);
end
