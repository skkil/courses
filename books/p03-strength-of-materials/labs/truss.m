function [N, R, free, spare] = truss(X, B, S, P)
% TRUSS  bar forces N (tension positive) and reactions R, plane or space
% X: one joint per row.  B: the two joints of each bar.  P: load on each joint
% S: one row [joint, direction] for each reaction, e.g. [1 0 1] or [1 0 0 1]
% free: motions that no bar stops.  spare: forces that balance without a load
[j, d] = size(X);  m = size(B, 1);  r = size(S, 1);  A = zeros(d*j, m + r);
for k = 1:m                                  % a bar in tension pulls both joints
  a = B(k,1);  b = B(k,2);  e = (X(b,:) - X(a,:))/norm(X(b,:) - X(a,:));
  A(d*(a-1) + (1:d), k) = e;  A(d*(b-1) + (1:d), k) = -e;
end
for k = 1:r,  A(d*(S(k,1)-1) + (1:d), m + k) = S(k, 2:end);  end
p = reshape(P', [], 1);  f = -pinv(A)*p;  free = null(A');  spare = null(A);
if size(free, 2) > 0,  disp(['free motions: ' num2str(size(free, 2))]),  end
if norm(A*f + p) > 1e-9*norm(p),  f(:) = NaN;  disp('the load moves it'),  end
if size(spare, 2) > 0,  disp('too many bars: N is not unique'),  end
N = f(1:m);  R = f(m+1:end);
end
