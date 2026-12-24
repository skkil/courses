function r = glmfit2(X, y, family, offset)
% Maximum likelihood by repeated weighted least squares, eta = X*b + offset
% family: 'binomial' (y is 0 or 1, log odds) or 'poisson' (counts, log mean)
  y = y(:);  b = 0;  bin = strcmp(family, 'binomial');
  if nargin < 4, offset = 0*y; end
  if bin, eta = log((y + 0.5)./(1.5 - y)); else, eta = log(y + 0.5); end
  for k = 1:100
    if bin, m = 1./(1 + exp(-eta));  w = m.*(1 - m);
    else, m = exp(eta);  w = m; end                % means and weights
    z = eta - offset + (y - m)./w;  old = b;       % targets of the weighted fit
    r.C = inv(X'*(w.*X));  b = r.C*(X'*(w.*z));  eta = X*b + offset;
    if max(abs(b - old)) < 1e-8*(1 + max(abs(b))), break, end
    if bin && max(abs(eta)) > 30, error('No estimate: separated classes?'), end
  end
  r.b = b;  r.se = sqrt(diag(r.C));  r.nu = numel(y) - numel(b);
  if bin, r.fit = 1./(1 + exp(-eta));  r.D = 2*sum(log(1 + exp(eta)) - y.*eta);
  else, r.fit = exp(eta);  r.D = 2*sum(y.*log(max(y, 1)./r.fit) - y + r.fit); end
end
