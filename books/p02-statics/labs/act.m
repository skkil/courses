function c = act(r, F)
% ACT  columns [force; moment about the origin] of the forces F at the points r
% one row for each force, with 2 numbers (plane) or 3 (space)
if size(r, 2) == 2,  c = [F, r(:,1).*F(:,2) - r(:,2).*F(:,1)]';
else,  c = [F, cross(r, F, 2)]';  end
end
