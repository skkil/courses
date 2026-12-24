% ch05_band.m  A phone on a rubber band: Q from the decay and from the peak
D = load('ch05_band.txt');  t = D(:,1);  a = D(:,2);     % a made-up record
[f, Q, df, dQ] = fitdecay(t, a, 1.6);
fprintf('fit:  f = %.4f +- %.4f Hz,  Q = %.1f +- %.1f\n', f, df, Q, dQ)
x = a - mean(a);  F = linspace(0.9*f, 1.1*f, 2001);      % drive with every F
P = abs(exp(-2i*pi*F'*t')*x).^2;  half = F(P > max(P)/2);
fprintf('peak at %.4f Hz, width at half power %.4f Hz\n', ...
  F(P == max(P)), max(half) - min(half))
fprintf('f/Q from the fit %.4f +- %.4f Hz\n', f/Q, f/Q*dQ/Q)
plot(F, P/max(P), 'b')
