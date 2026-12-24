function [v, i, p] = nodesolve(parts, w)
% NODESOLVE  voltages, currents and powers of a linear network
% One row of the cell array parts for each part. Nodes: 1, 2, 3, ..., and 0 for reference.
%   {'R', name, n1, n2, ohms}      {'V', name, n1, n2, volts}    v(n1) - v(n2) = volts
%   {'L', name, n1, n2, henries}   {'I', name, n1, n2, amperes}  runs n1 -> source -> n2
%   {'C', name, n1, n2, farads}    {'O', name, out, plus, minus} op amp, v(plus)=v(minus)
%   {'E', name, n1, n2, [a b k]}   voltage source, v(n1) - v(n2) = k*(v(a) - v(b))
%   {'G', name, n1, n2, [a b k]}   current source, k*(v(a) - v(b)) from n1 to n2
% v: node voltages.  i: current through each part, from n1 to n2.  p: power it takes in.
% w > 0 (default 0): all sources are sines of this angular frequency, v and i are
% complex amplitudes, and p = v*conj(i)/2, so real(p) is the mean power.
if nargin < 2, w = 0; end
m = size(parts, 1);  n = max(max(cell2mat(parts(:,3:4))));
a = [];  b = zeros(n+1+m, 1);  q = zeros(m, 2);      % unknowns: v(0)..v(n), all i
for k = 1:m
  [t, name, x, y, z] = parts{k,:};  j = n+1+k;  c = [];
  switch t                                 % row j: e(1)*(vx - vy) + e(2)*i = b(j)
    case 'R', e = [1/z, -1];
    case 'L', e = [1, -1i*w*z];
    case 'C', e = [1i*w*z, -1];
    case 'V', e = [1, 0];  b(j) = z;
    case 'I', e = [0, 1];  b(j) = z;
    case 'E', e = [1, 0];  c = z;
    case 'G', e = [0, 1];  c = z;
    case 'O', e = [0, 0];  c = [y z 1];  y = 0;      % ideal, with negative feedback
    otherwise, error('%s has an unknown type.', name)
  end
  q(k,:) = [x y] + 1;                      % i leaves node x and enters node y
  a = [a; x+1 j 1; y+1 j -1; j x+1 e(1); j y+1 -e(1); j j e(2)];
  if ~isempty(c) && max(c(1:2)) > n, error('%s: unknown control node.', name), end
  if ~isempty(c), a = [a; j c(1)+1 -c(3); j c(2)+1 c(3)]; end
end
K = sparse(a(:,1), a(:,2), a(:,3));  K = K(2:end,2:end);     % v(0) = 0 is left out
[L, U, P, Q] = lu(K);                      % elimination in a good order
if any(abs(diag(U))' <= 1e-14*full(max(abs(P*K*Q))))
  error('No solution, or more than one. Check the sources and node 0.')
end
s = Q*(U\(L\(P*b(2:end))));  v = s(1:n);  i = s(n+1:end);
u = [0; v];  p = (u(q(:,1)) - u(q(:,2))).*conj(i);
if w > 0, p = p/2; end
end
