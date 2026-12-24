function [x, fs, truth] = maketune()
% Eight plucked notes. Columns of truth: start (s), length (s), frequency (Hz).
fs = 8000;
key    = [67   69   71   71   74   69   62   55];     % 69 is A4 = 440 Hz
start  = [0.20 0.60 1.00 1.30 1.60 2.20 2.80 3.30];
long   = [0.38 0.38 0.28 0.28 0.58 0.35 0.48 0.60];
f = 440*2.^((key - 69)/12);                           % 12 half tones: factor 2
x = zeros(1, 4.2*fs);
for j = 1:8
    t = 0:1/fs:long(j);  y = 0*t;
    for h = 1:4                                       % the tone and overtones
        strength = [0.4 1 0.6 0.3];
        y = y + strength(h)*exp(-1.5*h*t).*sin(2*pi*h*f(j)*t);
    end
    y = y.*min(1, (long(j) - t)/0.02);                % fades out in 20 ms
    k = round(start(j)*fs) + (1:numel(t));
    x(k) = x(k) + 0.3*y;
end
truth = [start; long; f]';
end
