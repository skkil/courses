function h = pointplane(q, p, n)
% Distance of q from the plane through p, positive on the side of n
h = dot(q - p, n)/norm(n);
end
