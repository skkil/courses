function [G, S] = bothsides(P, Q, R, a)
% both sides of two theorems for F = (P, Q, R) and the ball of radius a
% G: flux out of the sphere, integral of div F over the ball
% S: circulation around the equator, flux of curl F up through the upper half-sphere
n = 100;  h = 1e-4;
d = @(f, x, y, z, k) (f(x + h*(k==1), y + h*(k==2), z + h*(k==3)) ...
                    - f(x - h*(k==1), y - h*(k==2), z - h*(k==3)))/(2*h);
[p, t, r] = ndgrid(((1:n) - 0.5)*pi/n, ((1:n) - 0.5)*2*pi/n, ((1:n) - 0.5)*a/n);
x = r.*sin(p).*cos(t);  y = r.*sin(p).*sin(t);  z = r.*cos(p);
dV = r.^2.*sin(p)*(pi/n)*(2*pi/n)*(a/n);
D = (d(P,x,y,z,1) + d(Q,x,y,z,2) + d(R,x,y,z,3)).*dV;
p = p(:,:,1);  t = t(:,:,1);                  % now the sphere r = a
u = sin(p).*cos(t);  v = sin(p).*sin(t);  w = cos(p);       % unit normal
dS = a^2*sin(p)*(pi/n)*(2*pi/n);  x = a*u;  y = a*v;  z = a*w;
f = (P(x,y,z).*u + Q(x,y,z).*v + R(x,y,z).*w).*dS;
G = [sum(f(:)), sum(D(:))];
c = ((d(R,x,y,z,2) - d(Q,x,y,z,3)).*u + (d(P,x,y,z,3) - d(R,x,y,z,1)).*v ...
   + (d(Q,x,y,z,1) - d(P,x,y,z,2)).*w).*dS;
t = ((1:n) - 0.5)*2*pi/n;  x = a*cos(t);  y = a*sin(t);  z = 0*t;
S = [sum(-P(x,y,z).*y + Q(x,y,z).*x)*2*pi/n, sum(c(w > 0))];
end
