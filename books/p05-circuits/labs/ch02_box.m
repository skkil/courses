% ch02_box.m  What is in the box? And an amplifier with a finite gain
d = load('ch02_box.txt');  R = d(:,1);  v = d(:,2);
[V, Rth, dV, dR] = fitsource(v(1:2:3)./R(1:2:3), v(1:2:3));     % only two loads
fprintf('two loads: %.3f V, %.0f ohm\n', V, Rth)
fprintf('  the other loads miss by at most %.3f V\n', max(abs(V*R./(R + Rth) - v)))
[V, Rth, dV, dR] = fitsource(v./R, v);
fprintf('six loads: %.3f +- %.3f V, %.0f +- %.0f ohm\n', V, dV, Rth, dR)
[P, k] = max(v.^2./R);
fprintf('most power %.2f mW at %d ohm, limit %.2f mW\n', 1000*P, R(k), 1000*V^2/4/Rth)
for A = [100 1e4 1e5]                      % gain of ten, 9 k and 1 k
  amp = {'V','Vin',1,0,0.1;   'E','U1',4,0,[1 2 A]; 'R','Rout',4,3,140
         'R','R2',3,2,9000;   'R','R1',2,0,1000;    'I','load',3,0,0};
  v0 = nodesolve(amp);  amp{6,5} = 1e-3;  v1 = nodesolve(amp);
  fprintf('A = %6d: gain %.4f, R_th = %.4f ohm\n', A, v0(3)/0.1, (v0(3) - v1(3))/1e-3)
end
