function [x, V, M, s, v, R] = beamsag(L, EI, S, P, w)
% BEAMSAG  shear force V, moment M, slope s, deflection v (up) of a beam, 0..L
% S: rows [place kind rise], kind 1 = support, 2 = clamp; rise: usually 0
% P: rows [x force];  w: rows [x1 x2 load per length], both downward, or []
% R: forces of the supports (upward), then the couples of the clamps (clockwise)
if isempty(P), P = [0 0]; end
if isempty(w), w = [0 L 0]; end
a = S(:,1)';  c = a(S(:,2) == 2);                  % supports, clamps
b = @(x, a, n) max(x - a, 0).^n .* (x >= a) / factorial(n);        % bracket
f = @(x, n) b(x, P(:,1)', n)*P(:,2) ...         % n = 0: V, 1: M, 2: EI s, 3: EI v
     + (b(x, w(:,1)', n+1) - b(x, w(:,2)', n+1))*w(:,3);
B = @(x, n) [b(x, a, n), (n > 0)*b(x, c, max(n-1, 0)), (n == 3)*x + (n == 2), 0*x + (n == 3)];
A = [B(L, 0); B(L, 1); B(a', 3); B(c', 2)];        % V = M = 0 behind the end,
r = [f(L, 0); f(L, 1); f(a', 3) + EI*S(:,3); f(c', 2)];  % supports
d = max(abs(A), [], 2);  A = A./d;  e = max(abs(A));   % scale rows and columns
q = ((A./e)\(r./d))./e';                             % reactions and two constants
x = unique([linspace(0, L, 1001)'; a'; P(:,1); w(:,1); w(:,2)]);
V = B(x,0)*q - f(x,0);  M = B(x,1)*q - f(x,1);
s = (B(x,2)*q - f(x,2))/EI;  v = (B(x,3)*q - f(x,3))/EI;  R = q(1:end-2);
if nargout == 0
  subplot(2,1,1), plot(x, M), grid on, ylabel('M')
  subplot(2,1,2), plot(x, v), grid on, ylabel('v'), xlabel('x')
end
end
