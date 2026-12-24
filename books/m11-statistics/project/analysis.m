% analysis.m  Rebuilds report.txt and both figures from summernights.csv.
% Needs readsummers, twogroup, permtest, tprob and tquant in the same folder.
rng(1);  file = 'summernights.csv';
[year, C, days, info] = readsummers(file, 'USC00301752');      % Cooperstown
[~, I, ~, info2] = readsummers(file, 'USC00304174');           % Ithaca
ok = @(v) v(~isnan(v));
old = 1:30;  new = 31:60;  same = 31:48;                       % 1961-90, 1991-2020, 1991-2008
main = twogroup(ok(C(old)), ok(C(new)), false);
p = permtest(ok(C(old)), ok(C(new)), @(x, y) mean(y) - mean(x));
half = twogroup(ok(C(old)), ok(C(same)), false);
near = twogroup(ok(I(old)), ok(I(new)), false);
d = C - I;                                                     % pairs: the same summer
jump = twogroup(ok(d(1:48)), ok(d(49:60)), false);

fid = fopen('report.txt', 'w');
line = @(name, r) fprintf(fid, '%-34s %6.2f  [%5.2f, %5.2f]  p %.1e\n', name, r.diff, r.ci, r.p);
fprintf(fid, 'Cooperstown: %d days, %d flagged, summers left out:', info.rows, info.flagged);
fprintf(fid, ' %d', info.lost);
fprintf(fid, '\nIthaca:      %d days, %d flagged, summers left out:', info2.rows, info2.flagged);
fprintf(fid, ' %d', info2.lost);
fprintf(fid, '\nmeans %.2f (s %.2f) and %.2f (s %.2f), standardized %.2f\n', ...
  mean(ok(C(old))), std(ok(C(old))), mean(ok(C(new))), std(ok(C(new))), main.size);
fprintf(fid, 'difference in degrees C, 95%% interval\n');
line('1991-2020 against 1961-1990', main);
fprintf(fid, '%-34s                      p %.1e\n', '  permutation test (9999)', p);
fprintf(fid, 'added after looking at the data\n');
line('1991-2008 against 1961-1990', half);
line('Ithaca, 1991-2020, 1961-1990', near);
line('gap to Ithaca, 2009-20, 1961-2008', jump);
fclose(fid);  type report.txt

figure(1), clf, plot(year, C, 'b.-', 'LineWidth', 1), hold on
plot([1961 1990], mean(ok(C(old)))*[1 1], 'k--')
plot([1991 2020], mean(ok(C(new)))*[1 1], 'k--')
ylabel('average summer night (degrees C)'), title('Cooperstown')
print('summers.png', '-dpng', '-r150')
figure(2), clf, plot(year, d, 'b.-', 'LineWidth', 1), hold on, plot([1961 2020], [0 0], 'k:')
ylabel('Cooperstown minus Ithaca (degrees C)'), title('The same summer at two stations')
print('neighbors.png', '-dpng', '-r150')
