% makelog.m  Writes counterlog.txt: a SIMULATED morning at one counter.
% Every second somebody arrives with probability 1/60, and a running service
% ends with probability 1/42. Nobody was observed, the numbers are invented.
rng(7);  n = 121;
gap = floor(log(rand(n, 1))/log(1 - 1/60)) + 1;
srv = floor(log(rand(n, 1))/log(1 - 1/42)) + 1;
arrive = cumsum(gap) - gap(1);              % the clock starts with customer 1
start = zeros(n, 1);  done = zeros(n, 1);  free = 0;
for k = 1:n
  start(k) = max(arrive(k), free);
  done(k) = start(k) + srv(k);
  free = done(k);
end
fid = fopen('counterlog.txt', 'w');
fprintf(fid, '%% SIMULATED by makelog.m: arrival, start and end of service in seconds\n');
fprintf(fid, '%5d %5d %5d\n', [arrive start done]');
fclose(fid);
