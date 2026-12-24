% plan.m  The flight by hand (Chapter 4), in AU and years
GM = 4*pi^2;  kms = 4.7404;  day = 365.256;  r2 = 1.5237;
a = (1 + r2)/2;  T = a^1.5/2;
v1 = sqrt(GM*(2 - 1/a));  v2 = sqrt(GM*(2/r2 - 1/a));  c2 = sqrt(GM/r2);
lead = 180 - 360*T/r2^1.5;                  % degrees by which Mars must be ahead
fprintf('first burn %.3f km/s, second %.3f km/s\n', (v1 - 2*pi)*kms, (c2 - v2)*kms)
fprintf('flight %.2f days, lead of Mars %.2f degrees\n', T*day, lead)
