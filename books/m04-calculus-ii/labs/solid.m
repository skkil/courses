function [V, S, xm] = solid(x, r)
% Volume, side surface, center of mass; radius r(k) at the place x(k)
h = diff(x);  p = r(1:end-1);  q = r(2:end);      % width, radii at both ends
v = pi*h.*(p.^2 + p.*q + q.^2)/3;                 % volumes of the pieces
V = sum(v);  S = sum(pi*(p + q).*sqrt(h.^2 + (q - p).^2));
xm = sum((x(1:end-1) + x(2:end))/2.*v + pi*h.^2.*(q.^2 - p.^2)/12)/V;
end
