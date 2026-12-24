function m = tipload(a, psi, ballast)
% TIPLOAD  load (kg) at which the crane tips, feet at x = -23, 13 and y = -18, 18 (cm)
x = a*cosd(psi);  y = a*sind(psi);
M = [1.20 0.05 0.09 ballast 0.045];          % board, mast, scale, ballast, boom
X = [-5 0; 0 0; x/4 y/4; -20 0; x/2 y/2];    % and where they are
e = [1 0; 0 1; 0 -1];  d = [13 18 18];       % three edges: outward normal, distance
r = M*(d - X*e');                            % moments that hold the crane, in kg cm
f = [x y]*e' - d;                            % lever arm of the load beyond the edge
r(f <= 0) = Inf;  m = min(r./abs(f));        % an edge that it doesn't reach is safe
end
