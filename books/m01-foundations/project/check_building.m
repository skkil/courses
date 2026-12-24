% check_building.m  the tests of the project
[P, E] = building();
fprintf('%d corners, %d edges\n', size(P, 1), size(E, 1))
q = turn([1 0 0], [0 0 0], [0 0 1], pi/2);
fprintf('quarter turn of (1,0,0) about z: error %.1e\n', norm(q - [0 1 0]))

len = @(P) sqrt(sum((P(E(:,1),:) - P(E(:,2),:)).^2, 2));
old = len(P);  Q = P;  worst = 0;
for m = 1:36
  Q = turn(Q, [4 0 0], [1 2 3], pi/18);       % a tilted axis is the harder test
  worst = max(worst, max(abs(len(Q) - old)));
end
fprintf('back after 36 turns: error %.1e\n', max(max(abs(Q - P))))
fprintf('largest change of an edge on the way: %.1e\n', worst)

[X, depth] = camera(P, [4 -24 8], [4 0 8]);
h = X(9:16, 2) - X(1:8, 2);                   % the eight tower edges, all 8 m high
fprintf('nearest %.4f at depth %.2f, farthest %.4f at depth %.2f\n', max(h), min(depth(1:8)), min(h), max(depth(1:8)))
fprintf('height times depth: from %.10f to %.10f\n', min(h.*depth(1:8)), max(h.*depth(1:8)))
