% ch04_whistle.m  Find a pitch, fool the sampler, measure the leakage
fs = 44100;  t = (0:2*fs-1)/fs;                 % two seconds of a whistle
x = 0.3*sin(2*pi*987.5*t) + 0.02*sin(2*pi*1975*t) + 0.01;
[f, A] = spectrum(x, fs);  [a, k] = max(A);
fprintf('whistle: %.1f Hz with amplitude %.4f\n', f(k), a)
fprintf('its overtone: %.4f, its mean: %.4f\n', A(f == 1975), A(1))
fs = 8000;  t = (0:fs-1)/fs;  x = sin(2*pi*5000*t);
[f, A] = spectrum(x, fs);  [a, k] = max(A);
fprintf('5000 Hz, sampled %d times a second: %.0f Hz\n', fs, f(k))
N = 1000;  n = 0:N-1;  x = cos(2*pi*100.5*n/N); % halfway between two lines
P = 2*abs(fft(x))/N;  [f, H] = spectrum(x, N);  k = 100 + 50;
fprintf('50 lines away: %.5f %% plain, %.5f %% with Hann\n', ...
        100*P(k + 1)/max(P), 100*H(k + 1)/max(H))
semilogy(f, P(1:501), 'k'),  hold on,  semilogy(f, H, 'b')
