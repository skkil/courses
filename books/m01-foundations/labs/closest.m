function [x, y] = closest(p, u, q, v)
% Closest points x = p + s u and y = q + t v of two lines that aren't parallel
n = cross(u, v);
x = p + dot(cross(q - p, v), n)/dot(n, n)*u;
y = q + dot(cross(q - p, u), n)/dot(n, n)*v;
end
