% ch02_silence.m  Find a hum in one second of sound and cancel it
fs = 8000;  f = 200;                     % readings per second, hum in hertz
t = (0:fs-1)/fs;
s = 0.6*cos(2*pi*f*t - 2.1) + 0.1*cos(2*pi*1270*t);   % hum and a high tone
[m, A, p] = fitwave(t, s, 1/f);
for late = [0 0.1 0.5 2.5]               % delay of the loudspeaker in ms
  rest = s - A*cos(2*pi*f*(t - p - late/1000));
  [m, R] = fitwave(t, rest, 1/f);        % R is the amplitude of what is left
  fprintf('%.1f ms late: %.3f of the hum left', late, R/A)
  if R > A, fprintf(', louder than before'), end
  fprintf('\n')
  % sound(rest/2, fs), pause(1.5)
end
