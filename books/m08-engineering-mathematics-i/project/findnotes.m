function notes = findnotes(x, fs)
% Rows: start (s), length (s), frequency (Hz) of each note in x.
M = 2^round(log2(0.128*fs));  hop = M/8;              % 0.128 s, a new one every 16 ms
[X, f, t] = pieces(x, fs, M, hop);
A = abs(X)*4/M;  A(f < 60, :) = 0;                    % amplitudes, without hum
loud = sqrt(sum(A.^2));  K = numel(t);
rise = zeros(1, K);
for k = 3:K-2
    rise(k) = sum(max(A(:, k+2).^2 - A(:, k-2).^2, 0));   % new energy
end
s = [];
for k = 7:K-6
    if rise(k) == max(rise(k-6:k+6)) && rise(k) > 0.1*max(rise)
        s = [s k];                                    % a note starts here
    end
end
notes = zeros(numel(s), 3);  s = [s K];
for j = 1:numel(s)-1
    p = min(s(j) + 5, s(j+1));                        % 80 ms later: only this note
    e = find(loud(p:s(j+1)) < 0.3*loud(p), 1);        % when it has died out
    if isempty(e),  stop = s(j+1);  else  stop = p + e - 1;  end
    notes(j, :) = [t(s(j)), t(stop) - t(s(j)), pitchof(A(:, p), f)];
end
end
