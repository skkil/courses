E = 11000;  I = 45*195^3/12;  L = 4000;  w = 1.5;     % joist: N and mm
x = linspace(0, L, 2001);  M = w*x.*(L - x)/2;
s = cumtrapz(x, M)/(E*I);  v = cumtrapz(x, s);        % slope and sag, up to a line
v = v - v(end)*x/L;                                   % the line that makes v(L) = 0
[x2, V2, M2, s2, v2] = beamsag(L, E*I, [0 1 0; L 1 0], [], [0 L w]);
z = 5*w*L^4/(384*E*I);                                % the table
fprintf('sag %.4f, beamsag %.4f, table %.4f mm\n', -min(v), -min(v2), z)
d = load('ch04_straw.txt');  L = d(:,1);  P = 9.81e-3*d(:,2);   % straws: mm, N
p = polyfit(log(L(4:6)), log(P(4:6)), 1);             % the three longest
fprintf('slope of log P against log L: %.2f\n', p(1))
EI = mean(P(4:6).*L(4:6).^2)/pi^2;                    % Euler, turned around
fprintf('EI = %.0f N mm^2, Euler says %.0f N for %.0f mm, the scale %.0f N\n', ...
        EI, pi^2*EI/L(1)^2, L(1), P(1))
loglog(L, P, 'o'), hold on, loglog(L, pi^2*EI./L.^2), grid on
xlabel('length (mm)'), ylabel('load (N)')
