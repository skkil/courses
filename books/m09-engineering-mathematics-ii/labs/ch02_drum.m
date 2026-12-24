% ch02_drum.m  The notes of a drum, and its sound
R = 0.15;  c = 100;  [f, m, n] = drumtones(R, c, 40);
fprintf('(%d,%d) %.1f Hz, ratio %.3f\n', [m(1:6) n(1:6) f(1:6) f(1:6)/f(1)]')
fs = 44100;  t = 0:1/fs:1.5;  y = 0*t;
for k = 1:40                                    % higher modes fade faster
    y = y + cos(2*pi*f(k)*t).*exp(-(2 + k/4)*t);
end
sound(y/max(abs(y)), fs)
