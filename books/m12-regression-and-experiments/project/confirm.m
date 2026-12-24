% Ten new drops of the chosen kind, one new copy, as on the second day.
% Run analyze first. With real paper: type your ten times into tnew.
new = repmat([K(k,:), 2, 17], 10, 1);  tnew = helisim(new);
fprintf('ten new drops: average %.2f, predicted %.2f to %.2f\n', mean(tnew), P(k,4:5))
