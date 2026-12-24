% ch03_wing.m  The wind around a wing, taken from the wind around a circle
al = 5*pi/180;  m = -0.08 + 0.08i;          % angle of the wind, center of the circle
a = abs(1 - m);  G = 4*pi*a*sin(al - angle(1 - m));  % radius, circulation
s = linspace(a, 3, 300)'*exp(1i*linspace(0, 2*pi, 600));  % a grid around 0
F = exp(-1i*al)*s + a^2*exp(1i*al)./s + 1i*G/(2*pi)*log(s);
z = m + s;  w = z + 1./z;                   % circle to wing
air = mod(floor(4*imag(F)), 2);             % stripes with equal amounts of air
subplot(1, 2, 1);  pcolor(real(z), imag(z), air);  shading flat;  axis equal
subplot(1, 2, 2);  pcolor(real(w), imag(w), air);  shading flat;  axis equal
chord = max(real(w(1,:))) - min(real(w(1,:)));
fprintf('circulation %.4f, chord %.3f, lift number %.3f\n', G, chord, 2*G/chord)
dF = @(z) exp(-1i*al) - a^2*exp(1i*al)./(z-m).^2 + 1i*G./(2*pi*(z-m));
u = exp(2i*pi*(1:400)/400);
for r = [1.5 4]                             % dz = i*z*dt on a circle around 0
  fprintf('around |z| = %.1f: %.4f\n', r, real(sum(dF(r*u).*1i*r.*u)*2*pi/400))
end
