% nohand.m  The program finds the flight without the formulas of Chapter 4
kms = 4.7404;  r2 = 1.5237;
v1 = fzero(@(v) farthest(v) - r2, [6.5 7.5]);           % which speed just gets there?
[d, t, w] = farthest(v1);  mars = 2*pi/sqrt(r2);        % speed on the circle of Mars
[s, r, v] = coast([1 0], [0 v1], t, 500);
E = sum(v.^2, 2)/2 - 4*pi^2./sqrt(sum(r.^2, 2));
fprintf('first burn %.3f km/s, second %.3f km/s, flight %.2f days, energy drift %.0e\n', ...
  (v1 - 2*pi)*kms, (mars - w)*kms, t*365.256, max(abs(E/E(1) - 1)))
