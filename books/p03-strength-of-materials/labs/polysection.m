function s = polysection(P)
% POLYSECTION area, centroid and second moments of a polygon (about its centroid)
% P: corners in order, one row [x y] each; with holes {outer, hole, hole, ...}
if ~iscell(P), P = {P}; end
S = zeros(1,6);                           % integrals of 1, x, y, x^2, y^2, xy
for j = 1:numel(P)
  x = P{j}(:,1);  u = x([2:end 1]);  y = P{j}(:,2);  v = y([2:end 1]);
  c = x.*v - u.*y;                        % twice the area of the triangle
  t = [c, c.*(x+u)/3, c.*(y+v)/3, c.*(x.^2+x.*u+u.^2)/6, ...
       c.*(y.^2+y.*v+v.^2)/6, c.*(x.*v+2*x.*y+2*u.*v+u.*y)/12]/2;
  t = sum(t, 1);  S = S + (1 - 2*(j > 1))*sign(t(1))*t;    % holes are negative
end
s.A = S(1);  s.c = S(2:3)/s.A;            % then parallel axes to the centroid
s.Ix = S(5) - s.A*s.c(2)^2;  s.Iy = S(4) - s.A*s.c(1)^2;
s.Ixy = S(6) - s.A*s.c(1)*s.c(2);
[Q, D] = eig([s.Ix -s.Ixy; -s.Ixy s.Iy]);
[s.I1, k] = max(diag(D));  s.I2 = min(diag(D));
s.theta = atan(Q(2,k)/Q(1,k))*180/pi;     % from the x-axis to axis 1, in degrees
end
