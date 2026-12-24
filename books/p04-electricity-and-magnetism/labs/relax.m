function [V, Ex, Ey] = relax(V, fixed, h)
% RELAX  potential between electrodes on a grid with the spacing h
% points with fixed = 1, and the edge, keep their V; E is minus the slope
[r, c] = size(V);  w = 2/(1 + pi/max(r, c));     % w > 1 overshoots a little
[J, I] = meshgrid(1:c, 1:r);
free = ~fixed & I > 1 & I < r & J > 1 & J < c;
for n = 1:10*max(r, c)
  for k = 0:1                                % like the squares of a chessboard
    A = V;  A(2:r-1,2:c-1) = (V(1:r-2,2:c-1) + V(3:r,2:c-1) ...
      + V(2:r-1,1:c-2) + V(2:r-1,3:c))/4;    % averages of four neighbors
    m = free & mod(I + J, 2) == k;  V(m) = V(m) + w*(A(m) - V(m));
  end
end
[Ex, Ey] = gradient(-V, h);
end
