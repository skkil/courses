function u = poissondisc(g, r, theta)
% Steady temperature at r < 1, theta of a disc of radius 1 with the rim g.
N = 4000;  p = (0.5:N)*2*pi/N;                  % middles of N arcs
G = g(p).*ones(1, N);  u = zeros(size(r));
for j = 1:numel(r)
    u(j) = mean(G.*(1 - r(j)^2)./(1 - 2*r(j)*cos(theta(j) - p) + r(j)^2));
end
end
