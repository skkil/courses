% ch03_axis.m  Field on the axis of a coil: computed turn by turn, and measured
[B, R, P] = coil(0, 200, 1.0, 0.010, 0.040, 0.5e-3);
fprintf('%.2f mT in the middle, %.2f ohm, %.2f W\n', 1e3*B, R, P)
D = load('ch03_phone.txt');            % cm, microtesla one way, the other way
d = D(:,1)/100;  M = (D(:,2) - D(:,3))/2;             % the coil alone
C = @(s) 1e6*coil(d + s + 0.020, 200, 1.0, 0.010, 0.040, 0.5e-3);
E = @(s) sum((M - C(s)).^2);           % s: depth of the sensor in the phone
s = fminsearch(E, 0.01);
fprintf('sensor %.2f cm inside the phone\n', 100*s)
fprintf('%5.1f cm: %6.1f measured, %6.1f computed\n', [100*(d + s), M, C(s)]')
semilogy(d + s, M, 'o');  hold on;  semilogy(d + s, C(s));  hold off
