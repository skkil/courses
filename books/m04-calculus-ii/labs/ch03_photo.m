% ch03_photo.m  Volume of a bottle from a photo
L = 24.0;                              % its height in cm, from a ruler
image(imread('bottle.jpg')), axis image
title('bottom center, top center, then up one side; end with Enter')
[a, b] = ginput;  z = a.' + 1i*b.';    % one click after the other
w = (z - z(1))/(z(2) - z(1))*L;        % the axis becomes 0 to L
x = real(w(3:end));  r = abs(imag(w(3:end)));
[V, S, xm] = solid([0 x L], [r(1) r r(end)]);
fprintf('%.0f cubic cm, center of mass %.1f cm up\n', V, xm)
