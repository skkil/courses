function t = helisim(sheet)
% Paper helicopters in the computer: falling times in seconds from 2.5 m.
% These are SIMULATED numbers. No paper was dropped.
% sheet: one row for each drop, in the order of the drops, with the columns
%   L     wing length in cm, 8 to 12
%   B     body width in cm, 2 to 4
%   clip  1 with a paper clip, 0 without
%   block 1 or 2 (the day)
%   copy  number of the paper helicopter: the same number is the same paper
% Give the whole sheet of an experiment in one call: every call folds new paper.
% Do not read on before your report is written. The effects are below.



















  L = sheet(:,1);  B = sheet(:,2);  clip = sheet(:,3) > 0;
  mass = 0.008*(10 + 5*L + 8*B) + 0.5*clip;          % grams, paper of 80 g/m^2
  v = sqrt(2*mass/1000*9.81./(1.2*0.35*pi*(L/100).^2));   % steady speed, m/s
  t = 2.5./v;
  wobble = ~clip.*(4 - B)/2;                         % light and narrow: it tumbles
  t = t.*(1 - 0.15*wobble) - 0.06*(sheet(:,4) == 2); % the second day is worse
  [~, ~, c] = unique(sheet(:,[1:3 5]), 'rows');
  paper = 0.04*randn(max(c), 1);                     % no two copies are alike
  for d = 1:2                                        % slowly worse within a day
    i = find(sheet(:,4) == d);  t(i) = t(i) - 0.005*((1:numel(i))' - 1);
  end
  t = round(100*(t + paper(c) + 0.08*randn(size(t))))/100;
end
