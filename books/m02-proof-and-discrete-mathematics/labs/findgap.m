function [k, c] = findgap(L)
% Row k of L says in which cases line k of a proof is true. Row 1 is what is given.
% Finds a line k that is false in a case c where all lines above it are true.
for k = 2:size(L, 1)
  c = find(all(L(1:k-1, :), 1) & ~L(k, :), 1);
  if ~isempty(c), return, end
end
k = NaN;  c = NaN;
end
