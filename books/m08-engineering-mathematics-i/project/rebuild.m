function y = rebuild(x, fs, n)
% x again, from only the n largest numbers in the spectrum of each piece.
M = 2^round(log2(0.128*fs));  hop = M/4;
X = pieces(x, fs, M, hop);
y = zeros(1, (size(X, 2) - 1)*hop + M);
for k = 1:size(X, 2)
    [~, order] = sort(abs(X(:, k)), 'descend');
    X(order(n+1:end), k) = 0;
    Y = [X(:, k); conj(X(M/2:-1:2, k))];              % with the mirror image
    j = (k-1)*hop + (1:M);
    y(j) = y(j) + real(ifft(Y)).'/2;                  % four windows add up to 2
end
y = y(M/2 + (1:numel(x)));
end
