% map.m  Field of one coil without its core: measured and computed
addpath('../labs')
D = load('fieldmap.txt');                       % mm, A, microtesla both ways
d = D(:,1)/1000;  M = (D(:,3) - D(:,4))/2./D(:,2);         % microtesla per ampere
C = @(s) 1e6*coil(d + s + 0.015, 150, 1, 4.5e-3, 0.030, 0.5e-3);
s = fminsearch(@(s) sum((M - C(s)).^2), 0.01);
fprintf('sensor %.1f mm inside the phone\n', 1000*s)
fprintf('%5.1f mm: %6.2f measured, %6.2f computed, ratio %.2f\n', [1000*(d+s+0.015), M, C(s), M./C(s)]')
