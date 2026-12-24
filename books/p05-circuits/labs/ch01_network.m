% ch01_network.m  The bridge as a parts list, then a net of 1 ohm resistors
parts = {'V','V1',4,0,9;    'R','Rs',4,1,1000; 'R','R1',1,2,1000; 'R','R2',2,0,4000
         'R','R3',1,3,4000; 'R','R4',3,0,1000; 'R','R5',2,3,2000};
[v, i, p] = nodesolve(parts);
fprintf('node voltages:%s V\n', sprintf(' %.4f', v))
fprintf('currents:%s mA\n', sprintf(' %.3f', 1000*i))
fprintf('powers:  %s mW\n', sprintf(' %.3f', 1000*p))
for N = [11 31 101]                          % N by N nodes, current into the middle
  id = reshape(1:N^2, N, N);  m = (N^2 + 1)/2;
  id(id >= m) = id(id >= m) - 1;  id(m) = 0;           % the middle is node 0
  a = id(1:N-1,:);  b = id(2:N,:);  c = id(:,1:N-1);  d = id(:,2:N);
  ends = [a(:) b(:); c(:) d(:)];  M = size(ends, 1);
  parts = [repmat({'R','R'}, M, 1), num2cell([ends, ones(M, 1)])];
  parts(M+1,:) = {'I','I1',id(m+1),0,1};     % 1 A leaves the net at a neighbor
  [v, i, p] = nodesolve(parts);
  fprintf('%5d nodes: %.5f ohm between neighbors, ', N^2, -v(id(m+1)))
  fprintf('powers cancel: %d\n', abs(sum(p)) < 1e-9)
end
