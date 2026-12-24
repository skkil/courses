% film.m  the building turns once about a vertical axis; every picture goes into film.gif
[P, E] = building();
c = [4 0 0];  n = [0 0 1];                    % the axis
K = [4 -24 8];  G = [4 0 8];                  % camera and the point it looks at
figure
for m = 0:35
  X = camera(turn(P, c, n, 2*pi*m/36), K, G);
  clf;  hold on;  axis equal;  axis off;  axis([-0.5 0.5 -0.55 0.25])
  for j = 1:size(E, 1)
    plot(X(E(j,:), 1), X(E(j,:), 2), 'b-')
  end
  drawnow
  print('frame.png', '-dpng', '-r72')
  A = imread('frame.png');  A = A(:,:,1);     % one gray value for each dot
  if m == 0
    imwrite(A, gray(256), 'film.gif', 'DelayTime', 0.1, 'LoopCount', Inf)
  else
    imwrite(A, gray(256), 'film.gif', 'WriteMode', 'append', 'DelayTime', 0.1)
  end
end
