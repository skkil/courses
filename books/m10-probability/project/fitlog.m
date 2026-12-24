function [a, b] = fitlog(file)
% Reads arrival, start and end of service (in seconds, one row per customer)
% and fits a geometric law to the gaps and to the service times.
  T = load(file);
  gap = diff(T(:,1));  srv = T(:,3) - T(:,2);
  a = 1/mean(gap);  b = 1/mean(srv);
  fprintf('gaps      mean %5.1f s  std %5.1f s  SE %4.1f s\n', mean(gap), std(gap), std(gap)/sqrt(numel(gap)))
  fprintf('services  mean %5.1f s  std %5.1f s  SE %4.1f s\n', mean(srv), std(srv), std(srv)/sqrt(numel(srv)))
  fprintf('log: mean wait %.1f s\n', mean(T(:,2) - T(:,1)))
end
