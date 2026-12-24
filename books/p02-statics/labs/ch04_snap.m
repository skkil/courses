k = 1e6;  b = 1;  h = 0.1;                    % N/m and m: two bars, rise h
U = @(y, P) k*(sqrt(b^2 + y.^2) - sqrt(b^2 + h^2)).^2 + P*y;
y = linspace(-0.2, 0.2, 4001);
[e, s, Pc] = equilibria(U, y, 300);
fprintf('300 N: equilibrium at y = %7.4f m, stability %2d\n', [e; s])
fprintf('snaps at %.1f N, shallow formula %.1f N\n', Pc, 2*k*h^3/(3*sqrt(3)*b^2))
fprintf('from y = %.4f m', max(equilibria(U, y, 0.9999*Pc)))
fprintf(' to y = %.4f m\n', equilibria(U, y, Pc))
for P = [0 200 Pc 600], plot(y, U(y, P)), hold on, end
d = load('ch04_rope.txt');  turns = d(:,1);   % turns, pull and load in N
r = log(d(:,2)./d(:,3));  a = 2*pi*turns;
mu = (a'*r)/(a'*a);                           % best line through zero
fprintf('rope: mu = %.3f, greatest miss of ln(T2/T1) %.2f\n', mu, max(abs(r - mu*a)))
