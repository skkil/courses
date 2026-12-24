function [X, depth] = camera(P, K, G)
% CAMERA  the picture of the points P, seen from K in the direction of G
a = (G - K)/norm(G - K);                      % forward
r = cross(a, [0 0 1]);  r = r/norm(r);        % to the right
u = cross(r, a);                              % up
X = zeros(size(P, 1), 2);  depth = zeros(size(P, 1), 1);
for k = 1:size(P, 1)
  v = P(k,:) - K;
  depth(k) = dot(v, a);
  X(k,:) = [dot(v, r), dot(v, u)]/depth(k);
end
end
