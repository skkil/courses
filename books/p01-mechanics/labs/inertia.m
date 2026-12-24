function c = inertia(f, a, b, shell)
% INERTIA  c in I = c*M*R^2 for the radius f(x), a <= x <= b, about the x-axis
% inertia(f, a, b): solid.   inertia(f, a, b, 1): only a thin skin, ends closed
x = linspace(a, b, 20001);  w = diff(x);  r = f(x(1:end-1) + w/2);
if nargin < 4,  m = r.^2.*w;  J = m.*r.^2/2;            % slices are disks
else  e = [f(a) f(b)];                                  % rings and two lids
  m = [2*r.*hypot(w, diff(f(x))), e.^2];  J = m.*[r.^2, e.^2/2];  end
c = sum(J)/sum(m)/max(f(x))^2;
end
