function s = notename(f)
% 441 gives 'A4'
names = {'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'};
key = round(69 + 12*log2(f/440));
s = sprintf('%s%d', names{mod(key, 12) + 1}, floor(key/12) - 1);
end
