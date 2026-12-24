% ch02_sensors.m  How many of 40 sensors carry new information?
t = (0:199)'/10;
S = [ones(200,1), t/20, sin(t), cos(2*t), exp(-t/5), sin(3*t)];  % six signals
M = cos((1:6)'*(1:40));                  % how much of each signal a sensor sees
M(:,2) = 2*M(:,1);  M(:,5) = M(:,3) + M(:,4);   % sensors 2 and 5 add nothing
T = S*M;  [C, N, R, p] = bases(T);       % T is the table, 200 by 40
fprintf('rank %d, null space %d, pivots%s\n', rank(T), size(N, 2), sprintf(' %d', p))
a = 1:100;  b = 101:200;                 % sensor 17 fails after row 100
w = T(a,p)\T(a,17);                      % learn its weights before
fprintf('largest error of C*R %.0e, ', max(max(abs(C*R - T))))
fprintf('of the rebuilt half %.0e\n', max(abs(T(b,p)*w - T(b,17))))
