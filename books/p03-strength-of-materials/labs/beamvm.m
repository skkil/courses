function [x, V, M, R] = beamvm(L, sup, P, w, C)
% BEAMVM shear force V(x), bending moment M(x), reactions R of a beam, 0..L
% sup: [a b] two supports, or 0 or L for one fixed end
% P: rows [x force];  w: rows [x1 x2 w1 w2], in between linear;  both downward
% C: rows [x couple], counterclockwise.  Leave out or write [] for none
if nargin < 5, C = []; end
if isempty(P), P = zeros(0,2); end
if isempty(w), w = zeros(0,4); end
if isempty(C), C = zeros(0,2); end
l = w(:,2) - w(:,1);                                % lengths of the loads
F = sum(P(:,2)) + sum(l.*(w(:,3)+w(:,4))/2);        % total load
G = P(:,1)'*P(:,2) + sum(l.*w(:,1).*(w(:,3)+w(:,4))/2 + l.^2.*(w(:,3)+2*w(:,4))/6) ...
    - sum(C(:,2));                                  % its clockwise moment about 0
if numel(sup) == 2                                  % two supports: R = [Ra Rb]
  Rb = (G - F*sup(1))/(sup(2) - sup(1));  R = [F - Rb, Rb];  C0 = zeros(0,2);
else                                                % fixed end: R = [force couple]
  R = [F, G - F*sup];  C0 = [sup R(2)];
end
Q = [sup(:) R(1:numel(sup))'; P(:,1) -P(:,2)];  C = [C; C0];   % all upward, all ccw
b = [0; L; Q(:,1); C(:,1); w(:,1); w(:,2)];         % places where something jumps
x = unique([linspace(0,L,1001)'; b; b - 1e-9*L]);   % and points just before them
V = 0*x;  M = 0*x;
for i = 1:size(Q,1)
  V = V + Q(i,2)*(x >= Q(i,1));  M = M + Q(i,2)*max(x - Q(i,1), 0);
end
for i = 1:size(C,1), M = M - C(i,2)*(x >= C(i,1)); end
for i = 1:size(w,1)
  u = min(max(x - w(i,1), 0), l(i));  k = (w(i,4) - w(i,3))/l(i);   % loaded part
  q = w(i,3)*u + k*u.^2/2;                          % its force
  V = V - q;  M = M - q.*(x - w(i,1)) + w(i,3)*u.^2/2 + k*u.^3/3;
end
if nargout == 0
  subplot(2,1,1), plot(x, V), grid on, ylabel('V')
  subplot(2,1,2), plot(x, M), grid on, ylabel('M'), xlabel('x')
end
end
