function s = fshow(F)
% FSHOW  the formula F as text
if ischar(F)
  s = F;                                      % a leaf: one letter
elseif strcmp(F{1}, 'not')
  s = ['~' fshow(F{2})];
else
  signs = {' & ', ' | ', ' => '};
  op = signs{strcmp(F{1}, {'and', 'or', 'imp'})};
  s = ['(' fshow(F{2}) op fshow(F{3}) ')'];
end
end
