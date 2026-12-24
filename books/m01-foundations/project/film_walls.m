% film_walls.m  the same film with walls: only those that face the camera, the far ones first
[P, E, W] = building();
c = [4 0 0];  n = [0 0 1];  K = [4 -24 8];  G = [4 0 8];
figure
for m = 0:35
  Q = turn(P, c, n, 2*pi*m/36);
  [X, depth] = camera(Q, K, G);
  [d, order] = sort(-mean(depth(W), 2));      % far walls come first
  clf;  hold on;  axis equal;  axis off;  axis([-0.5 0.5 -0.55 0.25])
  for j = order'
    p = Q(W(j,1),:);
    normal = cross(Q(W(j,2),:) - p, Q(W(j,3),:) - p);
    if dot(normal, K - p) > 0                 % the wall faces the camera
      fill(X(W(j,:), 1), X(W(j,:), 2), [0.93 0.95 0.98])
    end
  end
  drawnow
  pause(0.05)
end
