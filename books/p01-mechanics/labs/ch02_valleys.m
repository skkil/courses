% ch02_valleys.m  Turning points and period for every energy
U = @(x) x.^4 - 2*x.^2;  E = [-0.9999 -0.9 -0.36 -1e-3 -1e-5 1e-3 0.44 100];
for i = 1:numel(E)
  [T(i), a, b] = period(U, 1, E(i), 1, 0.001);
  fprintf('E = %7g  from %7.4f to %6.4f  T = %.4f\n', E(i), a, b, T(i))
end
fprintf('small swings: %.4f\n', 2*pi/sqrt(8))
x = linspace(-1.7, 1.7, 300);  plot(x, U(x), 'b')
