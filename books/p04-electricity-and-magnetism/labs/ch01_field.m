% ch01_field.m  One function for the field of any set of point charges
x = ((1:200)' - 0.5)/200 - 0.5;             % a rod of 1 m with 1 nC
E = efield([x 0*x 0*x], 0*x + 1e-9/200, [0 0.05 0]);
fprintf('rod, 5 cm away: %.3f N/C, formula %.3f\n', ...
  E(2), 8.98755/(0.05*sqrt(0.05^2 + 1/4)))
e = 1.602177e-19;  m = 6.6447e-27;          % alpha particle, gold nucleus at 0
for n = [2000 4000]
  [t, r] = stepforce(@(t, r, v) 2*e*efield([0 0 0], 79*e, r), m, ...
    [-2e-12 5e-14 0], [1.5e7 0 0], 2.7e-19, n);
  w = r(end,:) - r(end-1,:);                % the last step shows the direction
  fprintf('%d steps: turned by %.2f degrees\n', n, atan2(w(2), w(1))*180/pi)
end
plot(r(:,1), r(:,2), 0, 0, 'ko');  axis equal
