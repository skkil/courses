% ch02_sensor.m  A platinum sensor and its inverse
A = 3.9083e-3;  B = -5.775e-7;
f = @(T) 100*(1 + A*T + B*T.^2);                      % temperature -> ohms
g = @(R) (-A + sqrt(A^2 - 4*B*(1 - R/100)))/(2*B);    % ohms -> temperature
fprintf('f(50) = %.2f ohms, g(150) = %.2f degrees\n', f(50), g(150))

T = linspace(0, 850, 1000);       % 1000 temperatures from 0 to 850
R = f(T);                         % 1000 resistances
fprintf('g undoes f at every point: %d\n', all(abs(g(R) - T) < 1e-9))

plot(T, R, 'b')                   % the sensor
hold on
plot(R, T, 'r')                   % coordinates exchanged: the inverse
plot([0 850], [0 850], 'k:')      % the line y = x
hold off
axis([0 850 0 850])
axis square
