function [x, y, R, px, py] = raindata()
% A night of rain (invented): R(j, i) in mm at the center x(i), y(j) of a
% cell of 1 km by 1 km, and the corners px, py of the county's border in km
x = 0.5:39.5;  y = 0.5:29.5;  [X, Y] = meshgrid(x, y);
R = 8 + 34*exp(-((X - 26).^2 + (Y - 19).^2)/130) ...
      + 12*exp(-((X - 9).^2 + (Y - 8).^2)/60);
R = round(10*R)/10;                            % a gauge shows tenths
px = [3 12 20 31 37 35 38 27 18  8  5];
py = [6  2  5  3 10 17 25 28 24 27 16];
end
