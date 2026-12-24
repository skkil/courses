function T = walk(x, y, Z, start, goal, fall, climb)
% a walk from start toward goal in steps of 10 m; each row of T is a point
% no step falls steeper than fall or climbs steeper than climb (degrees)
s = 10;
a = pi/36*[0 reshape([1:35; -(1:35)], 1, 70) 36]';      % turns 0, 5, -5, 10, -10, ...
T = start;  h = interp2(x, y, Z, start(1), start(2));
while norm(goal - T(end,:)) > s && size(T, 1) < 1500
  d = goal - T(end,:);  w = atan2(d(2), d(1));          % direction of the goal
  qx = T(end,1) + s*cos(w + a);  qy = T(end,2) + s*sin(w + a);
  rise = interp2(x, y, Z, qx, qy) - h;                  % NaN outside the map
  k = find(rise >= -s*tand(fall) & rise <= s*tand(climb), 1);
  if isempty(k), warning('stuck'), break, end
  T(end+1,:) = [qx(k) qy(k)];  h = h + rise(k);
end
end
