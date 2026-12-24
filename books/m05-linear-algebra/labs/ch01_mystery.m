% ch01_mystery.m  One elimination balances a reaction and finds a hidden map
R = reduce([8 0 -1 0; 18 0 0 -2; 0 2 -2 -1]);       % carbon, hydrogen, oxygen
x = [-R(:, 4); 1];  t = 1;                % the free unknown x4 is 1
while any(abs(t*x - round(t*x)) > 1e-9), t = t + 1; end     % all four whole?
fprintf('%d C8H18 + %d O2 = %d CO2 + %d H2O\n', round(t*x))
turn  = @(v) [cos(v) -sin(v) 0; sin(v) cos(v) 0; 0 0 1];
shear = @(k) [1 k 0; 0 1 0; 0 0 1];
shift = @(p) [1 0 p(1); 0 1 p(2); 0 0 1];
F = [0 4 4 2 0 0 4; 0 0 3 5 3 0 3; ones(1, 7)];     % a house, a point per column
M = shift([7 1])*turn(pi/6)*shear(0.5);  G = M*F;   % the drawing that we find
plot(F(1,:), F(2,:)), hold on, plot(G(1,:), G(2,:)), axis equal
k = [1 2 4];                              % two corners and the top
R = reduce([F(:, k)', G(:, k)']);  N = R(:, 4:6)';  % solves N*F(:,k) = G(:,k)
disp(N(1:2, :))
fprintf('The undone drawing misses by %.0e\n', max(max(abs(inv(N)*G - F))))
