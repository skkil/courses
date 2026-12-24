% ch04_days.m  A line and a wave for the day length in Seoul, then rounding
t = [21 52 80 111 141 172 202 233 264 294 325 355]'/365;        % years
b = [600 663 730 803 861 886 863 805 733 662 600 574]';         % minutes
A = [ones(12,1), t, cos(2*pi*t), sin(2*pi*t)];
[x, r] = lsfit(A, b);
fprintf('b = %.2f %+.2f t %+.2f cos(2 pi t) %+.2f sin(2 pi t)\n', x)
fprintf('residuals:');  fprintf(' %.1f', r);  fprintf('\n')
fprintf('all entries of A''r below 1e-9: %d\n', max(abs(A'*r)) < 1e-9)
p = polyfit(t, b, 1);  fprintf('the line alone: %.2f %+.2f t\n', p(2), p(1))
H = hilb(8);  [Q, R] = qr(H);  G = gs(H);
off = @(Q) max(max(abs(Q'*Q - eye(8))));  % how far from orthonormal
fprintf('Q''Q - I for the Hilbert matrix: qr %.0e, gs %.0e\n', off(Q), off(G))
