function T = downhill(x, y, Gx, Gy, start)
% steepest descent from start in steps of 5 m; each row of T is a point
T = start;
while size(T, 1) < 3000
  p = T(end,:);
  g = [interp2(x, y, Gx, p(1), p(2)), interp2(x, y, Gy, p(1), p(2))];
  if any(isnan(g)), T(end,:) = [];  break, end          % outside the map
  T(end+1,:) = p - 5*g/norm(g);
  if size(T, 1) > 40 && norm(T(end,:) - T(end-40,:)) < 25, break, end    % going around in a hollow
end
end
