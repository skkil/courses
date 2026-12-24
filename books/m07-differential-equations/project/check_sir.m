% check_sir.m  five tests of the engine; each number should be nearly 0
b = 1.7;  g = 0.45;  start = [760 3 0];  t = 0:0.1:30;
[I, S, R] = solve_sir(b, g, start, t);
fprintf('total: %.0e\n', max(abs(S + I + R - 763)))
H = I + S - 763*g/b*log(S);
fprintf('conserved quantity: %.0e\n', max(abs(H - H(1))))
I = solve_sir(0, g, start, t);
fprintf('nobody infects: %.0e\n', max(abs(I - 3*exp(-g*t'))))
I = solve_sir(b, 0, start, t);
fprintf('nobody recovers: %.0e\n', max(abs(I - 763./(1 + 760/3*exp(-b*t')))))
t = 0:0.01:14;  p = max(solve_sir(b, g, start, t));
q = max(solve_sir(b, g, start, t, 0, 0, 0.5e-7));
fprintf('peak %.2f, half the tolerance moves it by %.0e\n', p, abs(p - q))
