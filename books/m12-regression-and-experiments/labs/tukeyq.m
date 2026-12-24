function q = tukeyq(p, k, nu)
% p-quantile of the studentized range (largest - smallest of k independent
% standard normal values)/s, simulated: 200,000 cases, about 0.5% off
  z = sort(randn(k, 200000));  v = 0;
  for i = 1:nu, v = v + randn(1, 200000).^2; end
  w = sort((z(k,:) - z(1,:))./sqrt(v/nu));
  q = w(ceil(p*200000));
end
