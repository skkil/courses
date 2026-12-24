function v = rosette(e, a, E, nu)
% ROSETTE  stresses v = [sx sy txy] from the strains e of three or more gauges
% a: angles of the gauges in degrees from x.  E, nu: elastic constants
a = a(:);  g = [cosd(a).^2, sind(a).^2, sind(a).*cosd(a)] \ e(:);   % ex, ey, gamma
v = E/(1 - nu^2)*[g(1) + nu*g(2), g(2) + nu*g(1), g(3)*(1 - nu)/2];
end
