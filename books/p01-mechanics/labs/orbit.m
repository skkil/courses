function [t, r, v, E, h] = orbit(GM, r0, v0, T, n)
% ORBIT  flight around a mass at (0,0) for the time T, n steps of stepforce
% E, h: energy and angular momentum per kilogram at each time
[t, r, v] = stepforce(@(t, r, v) -GM*r/norm(r)^3, 1, r0, v0, T, n);
s = sqrt(sum(r.^2, 2));  E = sum(v.^2, 2)/2 - GM./s;
h = r(:,1).*v(:,2) - r(:,2).*v(:,1);
if max(abs(h/h(1) - 1)) > 1e-9,  warning('angular momentum drifts'),  end
if max(abs(E - E(1))) > 0.01*GM/min(s),  warning('energy: more steps!'),  end
end
