% ch03_through.m  The polynomial through given points
through = @(x, y) polyfit(x, y, numel(x) - 1);     % its coefficients
misses  = @(x, y) y - polyval(through(x, y), x);   % should be close to 0
