% ch03_mirrors.m  Follow a beam over three mirrors through (0, 0, 0)
reflect = @(d, n) d - 2*dot(d, n)/dot(n, n)*n;
N = [1 0 0; 0 1 0; 0 0 1];       % row k is the normal of mirror k
x = [3 4 5];                     % the lamp
d = [-1 -2 -3]/norm([1 2 3]);    % the direction of the beam
start = d;  way = x;
for step = 1:3
  for k = 1:3                    % how far to each mirror?
    t(k) = -dot(x, N(k,:))/dot(d, N(k,:));
  end
  t(t < 1e-9) = Inf;             % behind us, or where we are now
  [tmin, k] = min(t);            % the nearest mirror ahead
  x = x + tmin*d;
  d = reflect(d, N(k,:));
  way = [way; x];                % one more row
  fprintf('mirror %d at (%5.2f, %5.2f, %5.2f), then (%6.3f, %6.3f, %6.3f)\n', k, x, d)
end
fprintf('|final direction + first direction| = %.1e\n', norm(d + start))
way = [way; x + 5*d];
plot3(way(:,1), way(:,2), way(:,3), '-o'), grid on, axis equal
