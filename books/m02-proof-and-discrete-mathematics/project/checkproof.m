function [ok, msg, bad, D] = checkproof(L)
% CHECKPROOF  each row of L is a line: formula, rule, numbers of the lines it uses
% bad: the first wrong line, or 0.  D(i,j) is true if line i rests on line j.
n = size(L, 1);  D = false(n);  ok = false;  msg = 'proved';  bad = 0;
is = @(F, op) iscell(F) && strcmp(F{1}, op);
for i = 1:n
  F = L{i,1};  rule = L{i,2};  r = L{i,3};  k = numel(r);
  if any(r < 1 | r >= i)
    bad = i;  msg = sprintf('line %d uses a line that is not above it', i);  return
  end
  G = L(r, 1);                                % the formulas of the lines used
  d = any(D(r,:), 1);                         % it rests on all that they rest on
  good = false;
  switch rule
    case {'given', 'assume'}
      good = k == 0;  d(i) = true;
    case 'and+'                               % A, B: A & B
      good = k == 2 && isequal(F, {'and', G{1}, G{2}});
    case 'and-'                               % A & B: A, or B
      good = k == 1 && is(G{1}, 'and') && (isequal(F, G{1}{2}) || isequal(F, G{1}{3}));
    case 'or+'                                % A, or B: A | B
      good = k == 1 && is(F, 'or') && (isequal(G{1}, F{2}) || isequal(G{1}, F{3}));
    case 'or-'                                % A | B, A => C, B => C: C
      good = k == 3 && is(G{1}, 'or') && isequal(G{2}, {'imp', G{1}{2}, F}) ...
             && isequal(G{3}, {'imp', G{1}{3}, F});
    case 'mp'                                 % A => B, A: B
      good = k == 2 && isequal(G{1}, {'imp', G{2}, F});
    case 'imp+'                               % assumed A, reached B: A => B
      good = k == 2 && strcmp(L{r(1),2}, 'assume') && isequal(F, {'imp', G{1}, G{2}});
      if good, d(r(1)) = false; end           % the assumption is closed
    case 'contra'                             % assumed A, reached B and ~B: ~A
      good = k == 3 && strcmp(L{r(1),2}, 'assume') && isequal(G{3}, {'not', G{2}}) ...
             && isequal(F, {'not', G{1}});
      if good, d(r(1)) = false; end
    case 'dn'                                 % ~~A: A
      good = k == 1 && isequal(G{1}, {'not', {'not', F}});
  end
  if ~good
    bad = i;  msg = sprintf('line %d: the rule %s does not give this', i, rule);  return
  end
  D(i,:) = d;
end
left = find(D(n,:) & strcmp(L(:,2)', 'assume'));
ok = isempty(left);
if ~ok
  msg = ['the last line still rests on the assumption in line' sprintf(' %d', left)];
end
end
