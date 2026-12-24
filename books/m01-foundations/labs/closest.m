function [x, y] = closest(p, u, q, v)
% Closest points x = p + s u and y = q + t v of two lines in space
n = cross(u, v);
if norm(n) < 1e-12*norm(u)*norm(v)       % parallel: start at x = p
  x = p;
  y = q + dot(p - q, v)/dot(v, v)*v;
else
  x = p + dot(cross(q - p, v), n)/dot(n, n)*u;
  y = q + dot(cross(q - p, u), n)/dot(n, n)*v;
end
end
