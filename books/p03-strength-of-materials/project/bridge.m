function [N, R, X, B] = bridge(W)
% BRIDGE  bar forces N (N, tension positive) of one truss under half of the load W (N)
% bars: 1-6 bottom, 7-11 top, 12-23 diagonals, each from left to right
% joints: 1-7 bottom, 8-13 top.  Needs truss.m of the folder labs.  Lengths in mm
h = 50*sqrt(3);
X = [(0:6)'*100, zeros(7,1); (0:5)'*100 + 50, h*ones(6,1)];
B = [(1:6)' (2:7)'; (8:12)' (9:13)'; reshape([1:6; 8:13; 8:13; 2:7], 2, [])'];
S = [1 1 0; 1 0 1; 7 0 1];                       % pin on the left, roller on the right
P = zeros(13, 2);  P(4,2) = -W/2;                % the bucket hangs from joint 4
[N, R] = truss(X, B, S, P);
end
