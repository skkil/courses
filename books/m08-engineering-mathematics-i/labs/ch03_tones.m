% ch03_tones.m  Coefficients, overshoot, a transform, and widths of pulses
sq = @(t) sign(sin(t));  n = 1:2:99;  x = linspace(0, pi, 20001);
c = ftnum(sq, 0, 2*pi, n)/(2*pi);
fprintf('square wave: largest error of 2|c_n| %.0e\n', max(abs(2*abs(c) - 4/pi./n)))
for N = [1 5 50]                               % sums of N sines
  S = 0*x;
  for m = n(1:N),  S = S + 4/(pi*m)*sin(m*x);  end
  fprintf('%2d sines: peak %.4f, energy %.4f\n', N, max(S), 2*sum(abs(c(1:N)).^2))
end
w = 0:0.5:10;  F = ftnum(@(t) exp(-abs(t)), -20, 20, w);
fprintf('exp(-|t|): largest error of F %.0e\n', max(abs(F - 2./(1 + w.^2))))
P = {@(t) exp(-t.^2/2), @(t) 1./cosh(t), @(t) max(1 - abs(t), 0), ...
     @(t) cos(pi/2*t).*(abs(t) < 1), @(t) exp(-abs(t))};   % five pulses
t = linspace(-25, 25, 500001);  h = t(2) - t(1);
for k = 1:5
  f = P{k}(t);  E = sum(f.^2);  df = diff(f)/h;
  Dt = sqrt(sum((t.*f).^2)/E);  Dw = sqrt(sum(df.^2)/E);
  fprintf('pulse %d: Dt = %.4f, Dw = %.4f, product %.4f\n', k, Dt, Dw, Dt*Dw)
end
fs = 44100;  s = (0:2*fs-1)/fs;  v = 0*s;      % two seconds of a sawtooth
for m = 1:10,  v = v + sin(2*pi*196*m*s)/m;  end
sound(0.2*v, fs)
