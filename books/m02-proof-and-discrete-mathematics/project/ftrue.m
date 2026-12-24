function t = ftrue(F, V)
% FTRUE  truth values of F in all rows of V (columns: P, Q, R, S)
if ischar(F)
  t = V(:, 'PQRS' == F);
elseif strcmp(F{1}, 'not')
  t = ~ftrue(F{2}, V);
else
  a = ftrue(F{2}, V);  b = ftrue(F{3}, V);
  switch F{1}
    case 'and',  t = a & b;
    case 'or',   t = a | b;
    case 'imp',  t = ~a | b;
  end
end
end
