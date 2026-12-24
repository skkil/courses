function [p, u] = planet(name, d)
% PLANET  position (AU) and velocity (AU per year), rows, d days after January 1, 2000, noon
% Mean elements of JPL for 1800 to 2050. The tilt of the orbit is left out.
c = d/36525;                                % centuries
if strcmp(name, 'earth')
  a = 1.00000261;  e = 0.01671123 - 0.00004392*c;
  L = 100.46457166 + 35999.37244981*c;  w = 102.93768193 + 0.32327364*c;
else
  a = 1.52371034 + 0.00001847*c;  e = 0.09339410 + 0.00007882*c;
  L = -4.55343205 + 19140.30268499*c;  w = -23.94362959 + 0.44441088*c;
end
M = (L - w)*pi/180;  w = w*pi/180;  x = M;
for k = 1:20,  x = x - (x - e*sin(x) - M)/(1 - e*cos(x));  end    % Kepler's equation
b = sqrt(1 - e^2);  R = [cos(w) sin(w); -sin(w) cos(w)];
p = a*[cos(x) - e, b*sin(x)]*R;
u = 2*pi/sqrt(a)*[-sin(x), b*cos(x)]/(1 - e*cos(x))*R;
end
