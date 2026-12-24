% check_walk.m  two walks from Mount Washington to Pinkham Notch, their numbers and a map
load heights.mat                                        % x, y (meters), Z (heights)
top = [2560 2190];  goal = [6540 610];
via = [3800 3170;  4650 3500;  4640 2700;  5000 2000];  % read off the map
direct = walk(x, y, Z, top, goal, 20, 5);
safe = top;  stops = [via; goal];
for k = 1:size(stops, 1)
  T = walk(x, y, Z, safe(end,:), stops(k,:), 20, 5);
  safe = [safe; T(2:end,:)];
end
fprintf('            length   drop  integral  step  ground  above 30   climb\n')
fprintf('direct    %6.0f m %6.1f %8.1f %6.2f %6.1f %7.0f m %6.1f\n', walkdata(x, y, Z, direct))
fprintf('safe      %6.0f m %6.1f %8.1f %6.2f %6.1f %7.0f m %6.1f\n', walkdata(x, y, Z, safe))
fprintf('distance from the goal: %.1f m and %.1f m\n', norm(direct(end,:) - goal), norm(safe(end,:) - goal))
contour(x, y, Z, 700:100:1900);  hold on;  axis equal
plot(direct(:,1), direct(:,2), 'k')
plot(safe(:,1), safe(:,2), 'r')
