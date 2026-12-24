function X = place(L, psi)
% PLACE  joints O, T, E, 2, 3 (cm). Column L: boom cable, stay 2, stay 3 (cm)
h = 50;  b = 45;  A = [-20 16; -20 -16];
t = A\((h^2 + sum(A.^2, 2) - L(2:3).^2)/2);  T = [t' sqrt(h^2 - t'*t)];    % mast top
u = [cosd(psi) sind(psi)];  p = u*t;  q = hypot(p, T(3));
w = atan2(T(3), p) - acos((b^2 + h^2 - L(1)^2)/(2*b*q));       % slope of the boom
X = [0 0 0; T; b*cos(w)*u b*sin(w); A zeros(2, 1)];
end
