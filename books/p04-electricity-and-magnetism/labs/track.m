function s = track(E, B, qm, r0, v0, T)
% TRACK  path of a charge in the fields E(r) and B(r), qm = q/m, column vectors
% rows of s: t, x, y, z, vx, vy, vz
f = @(t, y) [y(4:6); qm*(E(y(1:3)) + cross(y(4:6), B(y(1:3))))];
[t, y] = ode45(f, [0 T], [r0(:); v0(:)], odeset('RelTol', 1e-9, 'AbsTol', 1e-9));
s = [t, y];
end
