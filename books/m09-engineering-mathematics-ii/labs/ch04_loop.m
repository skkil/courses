% ch04_loop.m  Count unstable poles from a curve, then invert two transforms
hold on
for K = [7 9]
  L = @(s) K./(s + 1).^3;
  plot(L(1i*tan(linspace(-1.57, 1.57, 2000))), 'b')
  n = sum(real(roots([1 3 3 1+K])) > 0);    % (s+1)^3 + K = 0
  fprintf('K = %d: %d turns, %d roots on the right\n', K, nyqcount(L), n)
end
plot(-1, 0, 'ko');  axis equal
for K = [2.2 2.3]                           % the late sensor
  fprintf('late, K = %.1f: %d turns\n', K, nyqcount(@(s) K*exp(-s)./(s + 1)))
end
t = [0.1 1 10];
y = invlap(@(s) exp(-sqrt(s)), t) - exp(-1./(4*t))./(2*sqrt(pi*t.^3));
w = invlap(@(s) 1./(s.^2 + 1), t) - sin(t);
fprintf('error for the pulse %.0e, for sin(t) %.0e\n', max(abs(y)), max(abs(w)))
