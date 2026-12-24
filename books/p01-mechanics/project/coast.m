function [t, r, v] = coast(r0, v0, T, n)
% COAST  the same flight with ode45, at n+1 equal times from 0 to T
GM = 4*pi^2;  opt = odeset('RelTol', 1e-9, 'AbsTol', 1e-9);
f = @(t, s) [s(3:4); -GM*s(1:2)/norm(s(1:2))^3];
[t, s] = ode45(f, linspace(0, T, n+1), [r0(:); v0(:)], opt);
r = s(:,1:2);  v = s(:,3:4);
end
