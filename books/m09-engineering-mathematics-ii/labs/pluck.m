function [A, y, fs] = pluck(p, h, L, f1)
% String of length L, pulled aside by h at x = p: amplitudes A(n) of the
% modes n = 1 to 200, and two seconds of sound with the pitch f1 in Hz.
n = 1:200;
A = 2*h*L^2./(pi^2*n.^2*p*(L - p)).*sin(n*pi*p/L);
fs = 44100;  t = (0:2*fs-1)/fs;  y = 0*t;
for m = n(n*f1 < fs/2)                          % tones the ear can get
    y = y + m*A(m)*cos(2*pi*m*f1*t).*exp(-(1 + 0.2*m)*t);  % force on the bridge
end
y = 0.8*y/max(abs(y));
end
