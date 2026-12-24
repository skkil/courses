function s = stretch(T, p)
% factor |det J| by which the map T changes areas or volumes near the point p
s = abs(det(jac(T, p)));                  % jac is from Chapter 1
end
