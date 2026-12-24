% Step 4: the notes against the truth.  Step 5: the rebuilt tune.
[x, fs, truth] = maketune();
notes = findnotes(x, fs);
fprintf('found %d notes of %d\n', size(notes, 1), size(truth, 1))
fprintf(' note   start  (true)   length (true)     Hz    (true)\n')
for j = 1:size(notes, 1)
    fprintf('  %-3s  %6.3f (%.2f)   %6.3f (%.2f)  %7.2f (%.2f)\n', notename(notes(j, 3)), ...
        notes(j, 1), truth(j, 1), notes(j, 2), truth(j, 2), notes(j, 3), truth(j, 3))
end
fprintf('largest error: start %.0f ms, pitch %.2f Hz\n', ...
    1000*max(abs(notes(:, 1) - truth(:, 1))), max(abs(notes(:, 3) - truth(:, 3))))
M = 2^round(log2(0.128*fs));
fprintf('\nall numbers kept: error %.0e\n', norm(rebuild(x, fs, M/2 + 1) - x)/norm(x))
for n = [1 2 3 5 10 20 40]
    y = rebuild(x, fs, n);  new = findnotes(y, fs);  same = 0;
    for j = 1:min(size(new, 1), 8)
        same = same + strcmp(notename(new(j, 3)), notename(truth(j, 3)));
    end
    fprintf('%2d numbers per piece: error %4.1f %%, storage %4.1f %%, %d notes right\n', n, ...
        100*norm(y - x)/norm(x), 100*3*n/(M/4), same)
end
% sound(rebuild(x, fs, 5), fs)
