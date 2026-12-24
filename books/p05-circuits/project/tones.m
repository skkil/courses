function f = tones(file)
% TONES  writes a wav file: a start tone, a pause, then 24 tones of half a second
% levels.m knows this order. Turn the volume down before you play it.
fs = 48000;  f = round(logspace(log10(60), log10(12000), 24));
t = (0:fs/2-1)/fs;  w = min(1, min(t, 0.5 - t)/0.02);     % soft start and end
x = [sin(2*pi*1000*t).*w, zeros(1, fs/2)];
for g = f, x = [x, sin(2*pi*g*t).*w]; end                 %#ok<AGROW>
if nargin, audiowrite(file, 0.3*[x, zeros(1, fs/2)]', fs); end
end
