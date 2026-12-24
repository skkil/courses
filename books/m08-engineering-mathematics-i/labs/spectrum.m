function [f, A] = spectrum(x, fs)
% SPECTRUM  amplitudes A of the tones in x at the frequencies f (in Hz)
% x: samples, fs of them a second; Hann window, a pure tone shows its amplitude
N = numel(x);  w = (1 - cos(2*pi*(0:N-1)/N))/2;
X = abs(fft(w.*reshape(x, 1, N)))/sum(w);
f = (0:floor(N/2))*fs/N;  A = 2*X(1:numel(f));
A(1) = A(1)/2;                               % the mean has no partner
if mod(N, 2) == 0,  A(end) = A(end)/2;  end  % neither has fs/2
end
