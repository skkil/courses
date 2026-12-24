function [N, u] = bars(B, F, held)
% BARS  forces N (tension positive) and shifts u of joints on one line, x to the right
% B: one row [i j k e g] for each bar between joint i and joint j to its right:
%    k = E*A/L, e = alpha*dT*L (its free stretch), g = gap that must close first, or 0
% F: outside force on each joint.  held: joints that can't move
n = numel(F);  on = true(size(B,1), 1);  go = setdiff(1:n, held);
for tries = 1:20
  K = zeros(n);  r = F(:);
  for b = find(on)'                             % each bar is a spring between i and j
    s = B(b,[1 2]);  k = B(b,3);  d = B(b,4) - B(b,5);
    K(s,s) = K(s,s) + k*[1 -1; -1 1];  r(s) = r(s) + k*d*[-1; 1];
  end
  u = zeros(n,1);  u(go) = pinv(K(go,go))*r(go);
  N = B(:,3).*(u(B(:,2)) - u(B(:,1)) - B(:,4) + B(:,5));
  new = B(:,5) == 0 | N < 0;                    % a bar with a gap can only push
  if all(new == on), break, end,  on = new;
end
N(~on) = 0;
end
