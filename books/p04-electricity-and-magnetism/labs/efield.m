function E = efield(r, q, P)
% EFIELD  field at the points P of charges q (a column) at r, one row a point
E = zeros(size(P));                         % SI units
for i = 1:numel(q)
  d = P - r(i,:);                           % from charge i to every point
  E = E + 8.98755e9*q(i)*d./sqrt(sum(d.^2, 2)).^3;
end
end
