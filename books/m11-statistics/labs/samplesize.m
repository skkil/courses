function n = samplesize(delta, sigma, alpha, power)
% Values needed to find a difference delta of a mean, two-sided level alpha,
% by the normal formula, with a simulated check of the t test
  z = @(p) -sqrt(2)*erfcinv(2*p);
  n = ceil(((z(1 - alpha/2) + z(power))*sigma/delta)^2);
  x = delta + sigma*randn(n, 20000);
  t = mean(x)./(std(x)/sqrt(n));
  fprintf('n = %d, simulated power of the t test %.3f\n', n, ...
    mean(abs(t) > tquant(1 - alpha/2, n - 1)))
end
