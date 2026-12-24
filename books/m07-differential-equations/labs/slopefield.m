function slopefield(f, w, P)
% SLOPEFIELD  y' = f(t, y) on the window w = [a b c d], a < t < b, c < y < d
% P: points [t; y], one per column; the solution through each is drawn
[T, Y] = meshgrid(linspace(w(1), w(2), 25), linspace(w(3), w(4), 19));
S = arrayfun(f, T, Y);  a = (w(2) - w(1))/60;  c = (w(4) - w(3))/45;
q = 1./hypot(1/a, S/c);                        % all lines equally long
plot([T(:) - q(:), T(:) + q(:)]', [Y(:) - q(:).*S(:), Y(:) + q(:).*S(:)]', 'b')
hold on,  axis(w)
near = @(y) y > 2*w(3) - w(4) && y < 2*w(4) - w(3);    % stop far outside
for p = P
  for b = setdiff(w([1 2]), p(1))              % backward, then forward
    [t, y] = ode45(@(t, y) f(t, y)*near(y), [p(1) b], p(2));
    plot(t, y, 'k')
  end
end
end
