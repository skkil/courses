function [e, s, Pc] = equilibria(U, q, P)
% EQUILIBRIA  of a system with one coordinate q and the potential energy U(q, P)
% q: fine grid, P: load > 0;  e: places with U' = 0, s: 1 stable, -1 unstable
% Pc: first load above P at which the number of equilibria changes
[e, s] = find0(U, q, P);
if nargout < 3, return, end
n = numel(e);  a = P;  b = 2*P;
while numel(find0(U, q, b)) == n && b < 1e9*P, a = b;  b = 2*b; end
for i = 1:50                                % halve [a, b]
  c = (a + b)/2;
  if numel(find0(U, q, c)) == n, a = c; else, b = c; end
end
Pc = b;
end
function [e, s] = find0(U, q, P)
q = q(:)';  m = (q(1:end-1) + q(2:end))/2;
g = diff(U(q, P))./diff(q);                 % slope of U at the midpoints m
k = find((g(1:end-1) <= 0) ~= (g(2:end) <= 0));     % it changes its sign here
e = m(k) - g(k).*(m(k+1) - m(k))./(g(k+1) - g(k));
s = sign(g(k+1) - g(k));                    % from - to +: a valley of U
end
