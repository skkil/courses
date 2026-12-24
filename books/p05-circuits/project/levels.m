function dB = levels(file)
% LEVELS  strength of the 24 tones of tones.m in a recording, in dB
f = tones();  [x, fs] = audioread(file);  x = x(:,1) - mean(x(:,1));
s = find(abs(x) > 0.1*max(abs(x)), 1);                    % the start tone begins
for m = 1:24
  k = s + round(fs*(0.6 + 0.5*m)) + (0:round(0.3*fs))';   % inside tone m
  t = k/fs;  A = [cos(2*pi*f(m)*t), sin(2*pi*f(m)*t)]\x(k);
  dB(m) = 20*log10(norm(A));                              %#ok<AGROW>
end
end
