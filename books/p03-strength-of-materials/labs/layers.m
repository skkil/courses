function s = layers(B)
% LAYERS  a beam section built of rectangles, from the bottom up (N and mm)
% B: one row [width height E] for each layer.  s.A area, s.y height of the
% neutral axis, s.EI stiffness, s.Z plastic modulus (one material only)
% s.sigma(M): stress at the lower and upper edge of each layer
% s.q(V): shear flow in N/mm between each layer and the next one
b = B(:,1);  h = B(:,2);  E = B(:,3);  n = numel(b);
t = cumsum(h);  a = t - h;  m = (a + t)/2;  A = b.*h;    % edges and centers
s.A = sum(A);  s.y = sum(E.*A.*m)/sum(E.*A);
s.EI = sum(E.*(b.*h.^3/12 + A.*(m - s.y).^2));
s.sigma = @(M) -M/s.EI*[E.*(a - s.y), E.*(t - s.y)];
Q = -cumsum(E.*A.*(m - s.y));                            % weighted with E
s.q = @(V) V/s.EI*Q(1:n-1);
k = find(cumsum(A) >= s.A/2, 1);                         % here half the area is reached
p = a(k) + (s.A/2 - sum(A(1:k-1)))/b(k);
f = @(u) abs(u - p).*(u - p)/2;  s.Z = sum(b.*(f(t) - f(a)));
end
