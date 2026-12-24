function N = nyqcount(L)
% NYQCOUNT  clockwise turns of L(iw) around -1 while w goes from -inf to inf
w = tan(linspace(-1, 1, 1e5)*(pi/2 - 1e-6));
turn = unwrap(angle(1 + L(1i*w)));
N = round((turn(1) - turn(end))/(2*pi));
end
