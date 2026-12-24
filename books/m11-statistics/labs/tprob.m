function p = tprob(t, nu)
% P(T <= t) for the t law with nu degrees of freedom
  p = betainc(nu./(nu + t.^2), nu/2, 1/2)/2;       % the tail beyond |t|
  p(t > 0) = 1 - p(t > 0);
end
