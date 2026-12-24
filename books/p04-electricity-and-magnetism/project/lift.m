% lift.m  The real gap, from pulls with 0 to 4 sheets of paper
D = load('lift.txt');  k = D(:,1);  F = 9.81*D(:,2);  p = 0.10e-3;
c = polyfit(2*k*p, 1./sqrt(F), 1);              % a line: slope*(paper + rest)
rest = c(2)/c(1);
mu0 = 1.25664e-6;  A = pi*0.004^2;
NI = 1/(c(1)*sqrt(mu0*A));                      % F = mu0*A*(NI)^2/(sum)^2 for two poles
fprintf('rest %.2f mm, slope fits %.0f ampere-turns\n', 1000*rest, NI)
fprintf('%d sheets: %5.2f kg measured, %5.2f kg from the line\n', [k, F/9.81, 1./polyval(c, 2*k*p).^2/9.81]')
plot(2*k*p, 1./sqrt(F), 'o', 2*k*p, polyval(c, 2*k*p))
