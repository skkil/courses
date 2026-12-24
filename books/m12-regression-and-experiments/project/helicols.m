function X = helicols(K, day)
% K: rows with L, B, clip. Columns: 1, day (-1, 1), L, B, C, LB, LC, BC
  f = [(K(:,1) - 10)/2, K(:,2) - 3, 2*K(:,3) - 1];    % levels -1 and 1
  X = [ones(size(K, 1), 1), 2*day - 3, f, f(:,1).*f(:,2), f(:,1).*f(:,3), f(:,2).*f(:,3)];
end
