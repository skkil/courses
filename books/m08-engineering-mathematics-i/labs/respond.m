function y = respond(h, g, dt)
% RESPOND  answer from rest to any input: the convolution h*g by trapezoids
% h: impulse response, g: input, rows of samples at the times 0, dt, 2*dt, ...
n = min(numel(h), numel(g));  h = h(1:n);  g = g(1:n);
y = conv(h, g);
y = dt*(y(1:n) - (h(1)*g + g(1)*h)/2);
end
