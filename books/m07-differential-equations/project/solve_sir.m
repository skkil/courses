function [I, S, R] = solve_sir(beta, gamma, start, t, drop, day, tol)
% SOLVE_SIR  an outbreak from start = [S I R] at the times t (3 or more)
% from this day on, contacts are lower by the share drop (0 to 1)
if nargin < 5,  drop = 0;  day = 0;  end
if nargin < 7,  tol = 1e-7;  end
N = sum(start);
new = @(t, y) beta*(1 - drop*(t >= day))*y(1)*y(2)/N;    % infections per day
f = @(t, y) [-new(t, y); new(t, y) - gamma*y(2); gamma*y(2)];
[~, Y] = ode45(f, t, start, odeset('RelTol', tol, 'AbsTol', tol*N));
S = Y(:,1);  I = Y(:,2);  R = Y(:,3);
end
