% our solution of Steps 1 to 3 of the project (run it in the folder project)
addpath ../labs
N = bridge(1);  fprintf('forces for W = 1: '), fprintf('%.3f ', N), fprintf('\n')
for k = 1:6
  F(k) = simbridge('pull', k);  M(k,:) = [simbridge('press', 110, k), simbridge('press', 80, k)];
end
fprintf('glued pairs tear at %.0f to %.0f N, mean %.0f\n', min(F), max(F), mean(F))
fprintf('110 mm: '), fprintf('%.1f ', M(:,1)), fprintf(' mean %.2f kg\n', mean(M(:,1)))
fprintf(' 80 mm: '), fprintf('%.1f ', M(:,2)), fprintf(' mean %.2f kg\n', mean(M(:,2)))
% E and relative bow that fit both means, for 10 x 2 mm and Y = 60 MPa
A = 20;  I = 10*2^3/12;  load1 = @(q, L) column(q(1)*1e4, 60, A, I, 1, L, 1, q(2)*L/100)/9.81;
miss = @(q) (load1(q,110)/mean(M(:,1)) - 1)^2 + (load1(q,80)/mean(M(:,2)) - 1)^2;
q = fminsearch(miss, [1 0.5]);  fprintf('E = %.1f GPa, bow %.2f mm at 100 mm\n', 10*q(1), q(2))
P = load1(q, 100);  W = P/max(-N);
s = [min(M(:,1)) max(M(:,1))]/mean(M(:,1));           % the scatter of the sticks
fprintf('one stick of 100 mm bears %.2f kg, so W = %.1f kg (%.1f to %.1f)\n', P, W, s*W)
fprintf('glue: W = %.0f kg, diagonals: W = %.0f kg\n', min(F)/max(N)/9.81, P/0.2887)
W86 = load1(q, 86)/max(-N);  fprintf('free length 86 mm: W = %.1f kg\n', W86)
fprintf('bars 9 doubled: %.1f kg, free length 86 mm %.1f kg\n', P/0.5774, load1(q,86)/0.5774)
