function [x, cross] = onetau(xstart, xend, tau)
% ONETAU  one storage element, constant sources: any voltage or current x(t)
% cross(y): the time at which x has the value y (between xstart and xend)
x = @(t) xend + (xstart - xend)*exp(-t/tau);
cross = @(y) tau*log((xstart - xend)./(y - xend));
end
