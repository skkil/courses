function r = reflect(d, n)
% Direction d after a mirror with the normal n (n of any length)
r = d - 2*dot(d, n)/dot(n, n)*n;
end
