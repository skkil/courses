function [year, night, days, info] = readsummers(file, station)
% Average night (daily minimum, degrees C) of each summer (June to August)
% of one station. Rules: a value with a quality flag is left out, and a
% summer with fewer than 80 good days is left out (NaN).
  fid = fopen(file);
  C = textscan(fid, '%s %f %s %f %s %s %s %f', 'Delimiter', ',', 'HeaderLines', 1);
  fclose(fid);
  mine = strcmp(C{1}, station);
  date = C{2}(mine);  value = C{4}(mine)/10;             % the file has tenths
  bad = ~cellfun('isempty', C{6}(mine));  hour = C{8}(mine)/100;
  if numel(unique(date)) < numel(date), error('a day occurs twice'), end
  year = (1961:2020)';  y = floor(date/10000);
  night = nan(60, 1);  days = zeros(60, 1);  info.hour = nan(60, 1);
  for k = 1:60
    in = y == year(k) & ~bad;  days(k) = sum(in);
    if any(in), info.hour(k) = median(hour(in)); end     % hour of reading
    if days(k) >= 80, night(k) = mean(value(in)); end
  end
  info.rows = numel(date);  info.flagged = sum(bad);
  info.lost = year(days < 80)';
end
