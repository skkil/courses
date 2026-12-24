function [c, C] = condnormal(m, S, idx, x)
% Normal vector N(m, S) with X(idx) = x: mean c, covariance C of the rest.
  rest = setdiff(1:numel(m), idx);
  B = S(rest, idx)/S(idx, idx);
  c = m(rest) + B*(x - m(idx));
  C = S(rest, rest) - B*S(idx, rest);
end
