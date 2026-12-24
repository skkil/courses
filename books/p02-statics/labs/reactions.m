function [f, free, spare] = reactions(A, p)
% REACTIONS  solves A*f + p = 0. A: columns of the reactions, p: sum of the loads
% free: motions [velocity; rotation] that no support stops
% spare: reactions that balance each other without a load
free = null(A');  spare = null(A);  f = -pinv(A)*p;
if norm(A*f + p) > 1e-9*norm(p),  f(:) = NaN;  disp('not held: the body moves')
elseif size(spare, 2) > 0,  disp('too many supports: f is not unique'),  end
end
