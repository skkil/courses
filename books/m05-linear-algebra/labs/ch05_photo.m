% ch05_photo.m  a photo from its first terms
A = mean(double(imread('face.png')), 3);        % one gray value for each dot
figure;  colormap(gray)
for tol = [0.2 0.1 0.05 0.02]
  [L, R, k, saved, err] = lowrank(A, tol);
  measured = norm(A - L*R', 'fro')/norm(A, 'fro');      % from all 240000 differences
  fprintf('k = %2d: %4.1f%% saved, error %5.2f%%, ', k, 100*saved, 100*measured)
  fprintf('as predicted: %d\n', abs(measured - err) < 1e-10)
  imagesc(L*R', [0 255]);  axis image;  pause(1)
end
