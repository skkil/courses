function e = coordcheck(f, sys)
% Laplacian of f(x, y, z) at a random point: scale factors against x, y, z.
% sys is 'cyl' for (r, theta, z) or 'sph' for (rho, phi, theta).
q = 0.5 + rand(1, 3);  d = 1e-3;  E = eye(3)*d;
if strcmp(sys, 'cyl')
    P = @(q) [q(1)*cos(q(2)), q(1)*sin(q(2)), q(3)];
    h = @(q) [1, q(1), 1];
else
    P = @(q) q(1)*[sin(q(2))*cos(q(3)), sin(q(2))*sin(q(3)), cos(q(2))];
    h = @(q) [1, q(1), q(1)*sin(q(2))];
end
F = @(p) f(p(1), p(2), p(3));  A = 0;  B = 0;
for j = 1:3
    w = @(q) prod(h(q))/(h(q)*E(:, j)/d)^2;       % h1*h2*h3/hj^2
    flux = @(s) w(q + s*E(j, :)/2)* ...
        (F(P(q + (s+1)*E(j, :)/2)) - F(P(q + (s-1)*E(j, :)/2)))/d;
    A = A + (flux(1) - flux(-1))/d;               % faces of a small cell
    B = B + (F(P(q) + E(j, :)) - 2*F(P(q)) + F(P(q) - E(j, :)))/d^2;
end
e = A/prod(h(q)) - B;
end
