% makerec.m  Two calculated "recordings" for readers without parts: set 6 of
% parts5.txt, the amplifier of opamp.lib, a sound card with a curve of its own, noise
addpath('../labs');  tones('tones.wav');  [x, fs] = audioread('tones.wav');
x = [zeros(9000, 1); x];  n = numel(x);  f = (1:floor(n/2))*fs/n;
K = load('parts5.txt');  card = 1./((1 + 30./(1i*f)).*(1 + 1i*f/18000));
[g, H] = tospice(tone([1 0 1], K(6,:)), 3, 1);           % setting 2 of the text
H = interp1([0 g 1e5], [H(1) H H(end)], f);  rand('twister', 1);
for j = 1:2
  if j == 1, T = card; else, T = 0.25*card.*H; end
  X = fft(x);  Y = zeros(n, 1);  Y(2:numel(f)+1) = X(2:numel(f)+1).*T.';
  y = 2*real(ifft(Y)) + 0.0005*(rand(n, 1) - 0.5) + 0.0005*sin(2*pi*50*(1:n)'/fs);
  name = {'direct.wav', 'knobs.wav'};  audiowrite(name{j}, y, fs);
end
