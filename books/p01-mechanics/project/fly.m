function [t, r, v, E, h] = fly(r0, v0, T, n, rule)
% FLY  n steps around the Sun up to the time T, in AU and years
% rule 1: old values only (Euler), 2: velocity first, 3: half a kick, move, half a kick
% r, v: one row per time.  E, h: energy and angular momentum per kilogram
GM = 4*pi^2;  dt = T/n;  t = (0:n)'*dt;
r = zeros(n+1, 2);  v = r;  r(1,:) = r0;  v(1,:) = v0;
pull = @(r) -GM*r/norm(r)^3;
for i = 1:n
  switch rule
    case 1
      r(i+1,:) = r(i,:) + v(i,:)*dt;
      v(i+1,:) = v(i,:) + pull(r(i,:))*dt;
    case 2
      v(i+1,:) = v(i,:) + pull(r(i,:))*dt;
      r(i+1,:) = r(i,:) + v(i+1,:)*dt;
    case 3
      half = v(i,:) + pull(r(i,:))*dt/2;
      r(i+1,:) = r(i,:) + half*dt;
      v(i+1,:) = half + pull(r(i+1,:))*dt/2;
  end
end
E = sum(v.^2, 2)/2 - GM./sqrt(sum(r.^2, 2));
h = r(:,1).*v(:,2) - r(:,2).*v(:,1);
end
