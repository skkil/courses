% half.m  The same pull with half the current
addpath('../labs')
d = 0.5e-3;  [~, R1, ~, l1] = coil(0, 150, 1, 4.5e-3, 0.03, d);
fprintf('300 turns: %.2f ohm, %.2f A, %.0f g copper, %.2f W in the wire\n', 2*R1, 1.5/(0.72+2*R1), 2*l1*pi*d^2/4*8.96e6, 2*R1*(1.5/(0.72+2*R1))^2)
[~, R1, ~, l1] = coil(0, 300, 1, 4.5e-3, 0.03, d);
fprintf('600 turns: %.2f ohm, %.0f g copper, current on the same cell %.2f A\n', 2*R1, 2*l1*pi*d^2/4*8.96e6, 1.5/(0.72+2*R1))
