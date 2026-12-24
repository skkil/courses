d = load('ch03_can.txt');  after = d(:,4) == 1;
e = 1e-6*(mean(d(~after,1:3)) - mean(d(after,1:3)));   % strain that the pressure made
v = rosette(e, [0 45 90], 70e3, 0.33);                % aluminum, MPa
r = stresspoint(v, 270);                              % yield stress 270 MPa
fprintf('strains %.0f %.0f %.0f microstrain\n', 1e6*e)
fprintf('principal stresses %.1f and %.1f MPa at %.1f degrees\n', r.s1, r.s2, r.theta)
R = 33;  t = 0.10;                                    % radius and wall in mm
fprintf('pressure %.3f MPa from s1, %.3f MPa from s2\n', r.s1*t/R, 2*r.s2*t/R)
fprintf('safety %.2f by Tresca, %.2f by von Mises\n', r.nT, r.nM)
a = (0:5:175)*pi/180;  n = [cos(a); sin(a)];          % normals of 36 cuts
f = [v(1) v(3); v(3) v(2)]*n;                         % force per area on each
s = sum(n.*f);  q = n(1,:).*f(2,:) - n(2,:).*f(1,:);  % its normal and shear parts
plot(s, q, 'o'), axis equal, axis ij, grid on         % shear downward: Mohr's circle
