function [est, se] = mle(negloglik, start)
% lowest point of -log L, standard errors from the curvature (Section 1.6)
  opt = optimset('TolX', 1e-8, 'TolFun', 1e-8, 'MaxFunEvals', 1e4);
  [est, low] = fminsearch(negloglik, start, opt);
  p = numel(est);  E = 1e-12*eye(p);  H = zeros(p);
  for i = 1:p                         % steps that raise -log L by 0.001
    while negloglik(est(:) + E(:,i)) < low + 0.001, E(i,i) = 2*E(i,i); end
  end
  for i = 1:p
    for j = 1:p                       % second derivatives
      f = @(a, b) negloglik(est(:) + a*E(:,i) + b*E(:,j));
      H(i,j) = (f(1,1) - f(1,-1) - f(-1,1) + f(-1,-1))/(4*E(i,i)*E(j,j));
    end
  end
  se = sqrt(diag(inv(H)));
end
