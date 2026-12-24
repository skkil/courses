function [m, I, dT, R] = design(N, d, g, mur)
% DESIGN  U magnet with N turns of wire d on two legs, on one AA cell
% g: gap at each pole (m), mur: of the steel.  m: load in kg, dT: warming in K
V = 1.5;  Rb = 0.25;  Rs = 0.47;                 % cell, its resistance, resistor
D = 8e-3;  L = 150e-3;  leg = 30e-3;             % core, way through the steel, one coil
mu0 = 1.25664e-6;  A = pi*D^2/4;
[~, R1] = coil(0, N/2, 1, D/2 + 0.5e-3, leg, d);  R = 2*R1;     % 0.5 mm of paper
I = V/(Rb + Rs + R);
B = min(mu0*N*I/(L/mur + 2*g), 1.6);             % steel gives up near 1.6 T
m = 2*B^2*A/(2*mu0)/9.81;                        % two poles
n = ceil(N/2/floor(leg/(1.1*d)));                % layers
S = 2*pi*(D + 1e-3 + 2*n*1.1*d)*leg;             % outside of both coils
dT = R*I^2/(10*S);                               % 10 W per square meter and K
end
