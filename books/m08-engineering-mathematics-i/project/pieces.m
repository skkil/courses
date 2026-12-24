function [X, f, t] = pieces(x, fs, M, hop)
% Spectra of overlapping pieces of M samples (M even), one column each.
x = [zeros(1, M/2), x(:)', zeros(1, M)];              % so that pieces are centered
K = floor((numel(x) - M)/hop) + 1;                    % number of pieces
w = 0.5 - 0.5*cos(2*pi*(0:M-1)/M);                    % Hann window
X = zeros(M/2 + 1, K);
for k = 1:K
    Y = fft(w.*x((k-1)*hop + (1:M)));
    X(:, k) = Y(1:M/2 + 1).';                         % the rest is a mirror image
end
f = (0:M/2)'*fs/M;                                    % Hz, one for each row
t = (0:K-1)*hop/fs;                                   % middle of each piece, s
end
