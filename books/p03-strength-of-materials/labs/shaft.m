function [D, m, tau, twist] = shaft(P, rpm, tmax, twmax, k, G, rho)
% SHAFT  outer diameter D (m) and mass per meter m of a round shaft, with
% the stress tau and the twist (degrees per meter) that it then has
% P: power, rpm: turns per minute, k: inner by outer diameter, 0 if solid
% tmax: greatest shear stress, twmax: greatest twist in degrees per meter
T = P/(2*pi*rpm/60);  c = pi/32*(1 - k^4);           % J = c*D^4
D = max((T/(2*c*tmax))^(1/3), (T/(c*G*twmax*pi/180))^(1/4));
m = rho*pi/4*D^2*(1 - k^2);
tau = T*D/2/(c*D^4);  twist = T/(G*c*D^4)*180/pi;
end
