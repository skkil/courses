% window.m  When is Mars as far ahead of the Earth as the plan asks?
plan
d = (datenum(2010, 1, 1):datenum(2036, 1, 1))';         % one row per day
for k = 1:numel(d)
  p = planet('earth', d(k) - datenum(2000, 1, 1.5));
  q = planet('mars', d(k) - datenum(2000, 1, 1.5));
  x(k) = mod(atan2(q(2), q(1))*180/pi - atan2(p(2), p(1))*180/pi - lead + 180, 360) - 180;
end
k = find(x(1:end-1) > 0 & x(2:end) <= 0 & x(1:end-1) < 90);     % the lead shrinks
disp(datestr(d(k), 'yyyy-mm-dd'))
fprintf('mean distance %.0f days\n', mean(diff(d(k))))
