function [P, E, W] = building()
% BUILDING  a small observatory: 39 corners, 66 edges, 31 walls (lengths in meters)
t = (22.5 + 45*(0:7)')*pi/180;                % eight directions, a flat side to the east
o = ones(8, 1);
P = [3*cos(t),   3*sin(t),   0*o              % 1 to 8    foot of the tower
     3*cos(t),   3*sin(t),   8*o              % 9 to 16   top of its wall
     2.2*cos(t), 2.2*sin(t), 10.2*o           % 17 to 24  bend in the roof
     0, 0, 11.2];                             % 25        tip
a = 3*cos(pi/8);  b = 11;                     % the hall runs east from x = a to x = b
P = [P
     a -2.5 0;  a 2.5 0;  a 2.5 4;  a 0 6;  a -2.5 4      % 26 to 30  west gable
     b -2.5 0;  b 2.5 0;  b 2.5 4;  b 0 6;  b -2.5 4      % 31 to 35  east gable
     b -0.8 0;  b 0.8 0;  b 0.8 2.4;  b -0.8 2.4];        % 36 to 39  door
E = [];  W = [];
for k = 1:8
  n = mod(k, 8) + 1;                          % the next corner, 1 after 8
  E = [E; k n; k+8 n+8; k+16 n+16; k k+8; k+8 k+16; k+16 25];
  W = [W; k n n+8 k+8 k+8; k+8 n+8 n+16 k+16 k+16; k+16 n+16 25 25 25];
end
for k = 1:5
  n = mod(k, 5) + 1;
  E = [E; k+25 n+25; k+30 n+30; k+25 k+30];
  W = [W; k+25 n+25 n+30 k+30 k+30];
end
E = [E; 36 39; 39 38; 38 37];
W = [W; 30 29 28 27 26; 31 32 33 34 35];      % gables; corners counterclockwise from outside
end
