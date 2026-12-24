% ch04_sweep.m  Phasors against time steps, then a radio station
w = 2*pi*1000;
loops = {'V','V1',1,0,5; 'R','R1',1,2,1e3; 'C','C1',2,0,100e-9; ...
         'L','L1',2,3,0.1; 'R','R2',3,0,1e3};
figure(1);  phasors(loops, w);  v = nodesolve(loops, w);
[err, msg] = system('ngspice -b ch04_loops.cir 2>&1');    % last 5 of 20 periods
N = load('ch04_loops.txt');
A = [cos(w*N(:,1)), -sin(w*N(:,1))]\N(:,2:3);             % best sines
s = A(1,:) + 1i*A(2,:);
fprintf('v3: %.4f V at %.2f degrees, ngspice %.4f V at %.2f degrees\n', ...
  abs(v(3)), angle(v(3))*180/pi, abs(s(2)), angle(s(2))*180/pi)
[err, msg] = system('ngspice -b ch04_tuner.cir 2>&1');
T = load('ch04_tuner.txt');  f = T(:,1);  h = 0*f;
for k = 1:numel(f)
  v = nodesolve({'V','V1',1,0,1; 'R','r1',1,2,6.283; 'L','L1',2,3,1e-4; ...
                 'C','C1',3,0,253.3e-12; 'R','RL',3,0,1e5}, 2*pi*f(k));
  h(k) = abs(v(3));
end
[top, k] = max(h);  b = f(h > top/sqrt(2));
fprintf('peak %.1f at %.1f kHz, 3 dB width about %.1f kHz\n', ...
  top, f(k)/1e3, (b(end) - b(1))/1e3)
fprintf('ngspice differs by %.1e of the peak\n', max(abs(h - T(:,2)))/top)
figure(2);  plot(f/1e3, h, 'b', f/1e3, T(:,2), 'k--')
