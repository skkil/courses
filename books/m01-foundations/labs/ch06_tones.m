% ch06_tones.m  A 200 Hz tone plus the same tone, delayed
fs = 48000;                          % samples per second
t = 0:1/fs:1;                        % one second of sound
tone = @(t) sin(2*pi*200*t);
for delay = [0 1.25 2.4 2.5]          % in milliseconds
  s = tone(t) + tone(t - delay/1000);
  R = 2*abs(cos(pi*200*delay/1000)); % the formula for the amplitude
  fprintf('%4.2f ms   largest value %.1e   formula %.4f\n', delay, max(abs(s)), R)
  % sound(s/2, fs), pause(1.5)       % remove the first % to listen
end
