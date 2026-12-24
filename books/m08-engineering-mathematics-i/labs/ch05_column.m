% Columns and Bessel functions: matrix, formula and series
one = @(x) ones(size(x));                     % the same load all along
lam = rodmodes(1, one, [1 0], 3);             % one end fixed, one free
fprintf('uniform, third: matrix %.4f, exact %.4f\n', lam(3), 6.25*pi^2)
lam = rodmodes(1, @(x) x, [0 1], 1);          % own weight, free at the top
p = zeros(1, 61);  p(61) = 1;                 % p(61 - n) belongs to s^n
for n = 3:3:60
    p(61 - n) = -p(64 - n)/(n*(n - 1));       % the recurrence
end
s = fzero(@(s) polyval(p, s), 2);
fprintf('own weight:     matrix %.4f, series %.4f\n', lam, s^3)
x = linspace(0, 12, 200);  term = one(x);  J = term;
for k = 1:40
    term = -term.*(x/2).^2/k^2;               % each term from the one before
    J = J + term;
end
fprintf('J_0: largest gap to besselj %.1e, ', max(abs(J - besselj(0, x))))
fprintf('first zero %.6f\n', fzero(@(x) besselj(0, x), 2.4))
plot(x, J, 'b', 'LineWidth', 1.5);  grid on
