function [d, t, w] = farthest(v1)
% FARTHEST  start from the Earth's circle with the speed v1:
% the farthest distance from the Sun in the first year, when, and the speed there
[t, r, v] = coast([1 0], [0 v1], 1, 20000);
[d, k] = max(sqrt(sum(r.^2, 2)));  t = t(k);  w = norm(v(k,:));
end
