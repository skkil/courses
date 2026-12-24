function d = describe(x)
% A fixed summary of a list of numbers, and three pictures of it
  lost = sum(isnan(x));  x = sort(x(~isnan(x)));  x = x(:);  n = numel(x);
  q = @(p) x(max(1, ceil(p*n)));                 % smallest value with share >= p
  med = (x(ceil(n/2)) + x(floor(n/2) + 1))/2;
  d = [n lost mean(x) std(x) std(x)/sqrt(n) x(1) q(0.25) med q(0.75) x(n)];
  fprintf('n %d, missing %d\n', d(1:2))
  fprintf('mean %.4g, s %.4g, SE %.3g\n', d(3:5))
  fprintf('min %.4g, quartile %.4g, median %.4g, quartile %.4g, max %.4g\n', d(6:10))
  w = d(9) - d(7);                               % box length, sets the width of the bars
  if w == 0, w = max(x(n) - x(1), 1)/10; end     % quartiles equal: a tenth of the range
  w = 2*w/n^(1/3);
  k = floor((x - x(1))/w) + 1;  c = accumarray(k, 1);
  subplot(3, 1, 1), bar(x(1) + w*((1:numel(c))' - 0.5), c/(n*w), 1), title('histogram')
  subplot(3, 1, 2), stairs(x, (1:n)'/n), title('share of the data up to x')
  iq = d(9) - d(7);  out = x < d(7) - 1.5*iq | x > d(9) + 1.5*iq;  in = x(~out);
  subplot(3, 1, 3), plot(d([7 9 9 7 7]), [1 1 2 2 1], 'b'), hold on
  plot(med*[1 1], [1 2], 'b'), plot([in(1) d(7)], [1.5 1.5], 'b')
  plot([d(9) in(end)], [1.5 1.5], 'b'), plot(x(out), 1.5 + 0*x(out), 'bo')
  hold off, ylim([0 3]), title('box plot')
end
