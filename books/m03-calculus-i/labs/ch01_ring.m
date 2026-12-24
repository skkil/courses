% ch01_ring.m  Two opposite points with the same temperature
place = 0:30:360;                        % degrees along the ring
temp = [26.1 27.4 28.9 29.3 28.2 27.0 25.2 22.8 23.9 26.5 28.1 27.7 26.1];
T = @(t) interp1(place, temp, mod(t, 360));
g = @(t) T(t) - T(t + 180);
[a, b, n] = bisect(g, 0, 180, 1e-9);
fprintf('%.4f degrees: %.4f\n', a, T(a))
fprintf('%.4f degrees: %.4f, after %d halvings\n', a + 180, T(a + 180), n)
