function v = aim(r0, target, T, v)
% AIM  the start velocity that leads from r0 to the target in the time T
% Newton's method from the guess v. The slopes come from two small changes of v.
for k = 1:12
  miss = shot(r0, v, T) - target;
  if norm(miss) < 1e-8,  return,  end
  e = 1e-6;
  J = [shot(r0, v + [e 0], T); shot(r0, v + [0 e], T)] - [1; 1]*(target + miss);
  v = v - miss/(J/e);                       % rows: change of miss = (change of v)*J/e
end
error('no velocity found, try another guess')
end
function p = shot(r0, v, T)
[t, r] = coast(r0, v, T, 2);  p = r(end,:);
end
