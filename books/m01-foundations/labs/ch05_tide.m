% ch05_tide.m  Unroll the circle, then fit a wave to a tide table
u = linspace(0, 2*pi, 200);
plot(cos(u), sin(u)), hold on            % the unit circle
plot(1.5 + u, sin(u))                    % its height against the angle
axis equal, title('The unrolled circle')
high_t = [2.0 14.5 26.7 39.2];  high_d = [4.72 4.66 4.73 4.69];
low_t  = [8.2 20.6 33.0 45.4];  low_d  = [1.47 1.52 1.49 1.52];
T = (high_t(4) - high_t(1))/3;           % three periods between four peaks
m = (sum(high_d) + sum(low_d))/8;
A = (sum(high_d) - sum(low_d))/8;
fprintf('T = %.2f h, mean %.2f m, amplitude %.2f m\n', T, m, A)
wave = @(t, m, A, T, p) m + A*cos(2*pi*(t - p)/T);
t = 0:2:48;                              % the gauge, every two hours
d = [3.94 4.73 4.01 2.43 1.49 2.06 3.59 4.63 4.21 2.71 1.59 1.88 3.33 ...
     4.58 4.46 3.10 1.73 1.67 2.95 4.33 4.54 3.36 1.92 1.59 2.71];
r = d - wave(t, m, A, T, high_t(1));
fprintf('residuals from %.3f to %.3f m\n', min(r), max(r))
figure, s = linspace(0, 48, 400);
plot(t, d, 'o'), hold on, plot(s, wave(s, m, A, T, high_t(1)))
xlabel('hours'), ylabel('depth in m'), legend('gauge', 'wave')
