% check_many.m  many inputs for every function; no error may leave its bound
F = {@bsqrt, @bexp, @bsin, @blog, @batan};  G = {@sqrt, @exp, @sin, @log, @atan};
name = {'bsqrt', 'bexp', 'bsin', 'blog', 'batan'};
X = {10.^linspace(-12, 12, 2000), linspace(-30, 12, 2000), linspace(-1000, 1000, 2000), ...
     10.^linspace(-300, 300, 2000), [-10.^linspace(-8, 8, 1000), 10.^linspace(-8, 8, 1000)]};
for k = 1:5
  out = 0;  most = 0;
  for x = X{k}
    [y, e] = F{k}(x);  err = abs(y - G{k}(x));
    out = out + (err > e);  most = max(most, err/e);
  end
  fprintf('%-6s %d of %d outside, largest error/bound %.2f\n', name{k}, out, numel(X{k}), most)
end
