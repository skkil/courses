function [s, c] = slopes(y, h)
% SLOPES  slope and second derivative from values y at equal steps h
s = (y(3:end) - y(1:end-2))/(2*h);       % one point on each side
c = diff(diff(y))/h^2;                   % the slope of the slopes
end
