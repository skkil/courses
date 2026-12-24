function kind = portrait(A)
% PORTRAIT  names the type of x' = A*x (A is 2 by 2) and draws trajectories
p = trace(A);  q = det(A);  kind = 'node';
if p^2 < 4*q,  kind = 'spiral';  end
if p < 0,  kind = ['stable ' kind];  else  kind = ['unstable ' kind];  end
if q < 0,  kind = 'saddle';  elseif q == 0,  kind = 'line of equilibria';
elseif abs(p) < 1e-12,  kind = 'center';  end
figure;  hold on;  t = linspace(-3, 3, 200);  X = zeros(2, 200);
for s = 2*pi*(1:12)/12
  for k = 1:200,  X(:,k) = expm(A*t(k))*[cos(s); sin(s)];  end
  plot(X(1,:), X(2,:), 'b');  plot(cos(s), sin(s), 'k.')
end
axis equal;  axis([-3 3 -3 3]);  title(kind)
end
