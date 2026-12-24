function sheet = runsheet()
% Two days. On each day a fresh copy of all eight helicopters, each dropped
% twice, the 16 drops in random order. Columns: L, B, clip, block, copy
  kinds = [8 2 0; 12 2 0; 8 4 0; 12 4 0; 8 2 1; 12 2 1; 8 4 1; 12 4 1];
  sheet = [];
  for day = 1:2
    s = [kinds, day*ones(8, 1), 8*(day - 1) + (1:8)'];
    s = [s; s];
    sheet = [sheet; s(randperm(16), :)];
  end
end
