function V = allrows()
% ALLROWS  the 16 rows of the truth table for P, Q, R, S
[S, R, Q, P] = ndgrid([1 0]);
V = [P(:), Q(:), R(:), S(:)] == 1;
end
