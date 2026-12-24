% ch02_echo.m  A loop that gets too eager, and an echo that comes and goes
t = 0:0.01:15;  figure;  hold on
for K = [1 3 6 9]
  [p, H, y] = machine(K, [1 3 2 K], 1, t);  % the closed loop
  plot(t, y, 'b')
  fprintf('K = %d: rightmost pole %7.4f, highest y %.2f\n', K, max(real(p)), max(y))
end
fs = 8000;  t = (0:4*fs-1)/fs;              % 4 s, or your own voice: see the text
x = 0.3*sin(2*pi*(200*t + 40*sin(3*t))).*abs(sin(5*t));
d = 400;                                    % the echo comes 50 ms late
for c = [0.6 1.1]
  b = [1 zeros(1, d-1) c];                  % 1 + c*z^(-d)
  y = filter(b, 1, x);                      % voice with echo
  r = filter(1, b, y);                      % echo taken out
  q = filter(1, b, round(y*32768)/32768);   % the same from a 16-bit file
  e = [max(abs(r - x)) max(abs(q - x))];
  fprintf('echo %.1f: error %.0e, from the file %.0e\n', c, e)
end
