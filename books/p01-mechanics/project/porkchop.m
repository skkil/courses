function [B, S, F] = porkchop(first, starts, flights)
% PORKCHOP  first burn (km/s) for a grid of start days and flight times (days)
% porkchop('2028-10-01', 0:10:100, 180:20:360) draws a map with level curves
d0 = datenum(first, 'yyyy-mm-dd') - datenum(2000, 1, 1.5);  B = nan(numel(flights), numel(starts));
for i = 1:numel(starts)
  [p, u] = planet('earth', d0 + starts(i));
  for j = 1:numel(flights)
    q = planet('mars', d0 + starts(i) + flights(j));
    try                                     % aim gives up on some of them
      B(j,i) = norm(aim(p, q, flights(j)/365.256, u*1.09) - u)*4.7404;
    catch
    end
  end
end
[S, F] = meshgrid(starts, flights);
[C, hc] = contour(S, F, B, [2.5:0.25:5 6 8]);  clabel(C, hc);  xlabel('start day');  ylabel('days of flight')
[b, k] = min(B(:));
fprintf('best: start %s, %d days, %.2f km/s\n', ...
  datestr(d0 + datenum(2000, 1, 1.5) + S(k), 'yyyy-mm-dd'), F(k), b)
end
