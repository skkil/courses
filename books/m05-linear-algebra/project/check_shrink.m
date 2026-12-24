% check_shrink.m  three sizes of a photo, four settings of the dial
photo = mean(double(imread('face.png')), 3);
disp('  size      quality   k   stored   error   |measured - predicted|')
worst = 0;
for step = [1 2 4]                          % every dot, every second, every fourth
  A = photo(1:step:end, 1:step:end);
  for quality = [80 90 95 98]
    [B, k, share, err] = shrink(A, quality);
    measured = norm(A - B, 'fro')/norm(A, 'fro');
    fprintf('%3d x %3d %6d %6d ', size(A), quality, k)
    fprintf('%7.1f%% %6.2f%%   %.0e\n', 100*share, 100*err, abs(measured - err))
    worst = max(worst, abs(measured - err));
  end
end
fprintf('all below 1e-10: %d\n', worst < 1e-10)
