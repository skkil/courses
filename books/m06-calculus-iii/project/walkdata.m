function d = walkdata(x, y, Z, T)
% numbers of a walk T: length on the map, height lost, minus the line integral
% of grad f, steepest step, steepest ground (degrees), meters on ground above 30 degrees, meters climbed
[Gx, Gy] = gradient(Z, x(2) - x(1), y(2) - y(1));
h = interp2(x, y, Z, T(:,1), T(:,2));
gx = interp2(x, y, Gx, T(:,1), T(:,2));  gy = interp2(x, y, Gy, T(:,1), T(:,2));
s = diff(T);  l = sqrt(sum(s.^2, 2));
m = @(v) (v(1:end-1) + v(2:end))/2;                     % mean at the two ends of a step
g = atand(sqrt(gx.^2 + gy.^2));
d = [sum(l), h(1) - h(end), -sum(m(gx).*s(:,1) + m(gy).*s(:,2)), ...
     max(atand(abs(diff(h))./l)), max(g), sum(l(m(g) > 30)), sum(max(diff(h), 0))];
end
