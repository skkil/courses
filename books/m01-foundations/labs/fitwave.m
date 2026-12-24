function [m, A, p] = fitwave(t, y, T)
% FITWAVE  the wave m + A*cos(2*pi*(t - p)/T) that fits the readings y best
% t: equally spaced, whole periods, more than two readings in each period
w = 2*pi/T;  m = mean(y);
a = 2*mean(y.*cos(w*t));  b = 2*mean(y.*sin(w*t));
A = sqrt(a^2 + b^2);
p = atan2(b, a)/w;                       % the time of a peak
end
