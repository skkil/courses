function [f, m, n] = drumtones(R, c, N)
% The N lowest frequencies f (Hz) of a round drum with radius R and wave
% speed c. Mode k has m(k) nodal diameters and n(k) nodal circles (rim too).
X = sqrt(8*N) + 6;  x = 0.5:0.05:X;  T = zeros(0, 3);
for m = 0:floor(X)                                % the first zero of J_m is > m
    J = besselj(m, x);  k = find(J(1:end-1).*J(2:end) < 0);
    for n = 1:numel(k)
        T(end+1, :) = [fzero(@(s) besselj(m, s), x(k(n) + [0 1])), m, n];
    end
end
T = sortrows(T);  T = T(1:N, :);
f = c*T(:, 1)/(2*pi*R);  m = T(:, 2);  n = T(:, 3);
end
