function [B, R, P, len] = coil(z, N, I, a, L, d)
% COIL  round coil of N turns, wound in layers on a tube of radius a, length L
% z: points on the axis from the middle of the coil, d: wire (copper). SI units.
mu0 = 1.25664e-6;  rho = 1.72e-8;      % ohm m, copper at 20 degrees C
p = 1.1*d;  n = floor(L/p);            % wire with enamel, turns in one layer
k = 0:N-1;  s = floor(k/n);            % layer of each turn: 0, 1, 2, ...
r = a + (s + 0.5)*p;                   % its radius
x = (mod(k, n) + 0.5 - n/2)*p;         % its place along the tube
B = zeros(size(z));
for j = 1:numel(z)                     % Biot-Savart, loop by loop
  B(j) = sum(mu0*I*r.^2./(2*((z(j) - x).^2 + r.^2).^1.5));
end
len = sum(2*pi*r);  R = rho*len/(pi*d^2/4);  P = R*I^2;
end
