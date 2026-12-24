function simulator
% SIMULATOR  a window with sliders for the outbreak of 1978
name = {'beta', 'gamma', 'sick on day 0', 'drop in contacts', 'from day'};
low = [0 0.05 1 0 0];  high = [4 1.5 30 1 13];  first = [1.2 0.4 3 0.5 3];
fig = figure('Position', [100 100 900 500]);
for k = 1:5
  y = 0.98 - 0.15*k;
  h.text(k) = uicontrol(fig, 'Style', 'text', 'Units', 'normalized', ...
    'Position', [0.02 y+0.05 0.25 0.05]);
  h.slider(k) = uicontrol(fig, 'Style', 'slider', 'Units', 'normalized', ...
    'Position', [0.02 y 0.25 0.05], 'Min', low(k), 'Max', high(k), ...
    'Value', first(k), 'Callback', @(src, event) redraw(guidata(fig)));
end
uicontrol(fig, 'Style', 'pushbutton', 'Units', 'normalized', ...
  'Position', [0.02 0.05 0.25 0.08], 'String', 'Fit to the school', ...
  'Callback', @(src, event) fitschool(guidata(fig)));
h.ax = axes('Parent', fig, 'Position', [0.35 0.12 0.62 0.8]);
h.name = name;  guidata(fig, h);  redraw(h)
end

function redraw(h)
for k = 1:5                               % read the sliders, write their values
  v(k) = get(h.slider(k), 'Value');
  set(h.text(k), 'String', sprintf('%s: %.2f', h.name{k}, v(k)))
end
N = 763;  start = [N - v(3), v(3), 0];  t = 0:0.05:20;
[I, S, R] = solve_sir(v(1), v(2), start, t);
J = solve_sir(v(1), v(2), start, t, v(4), v(5));
[day, bed] = schooldata();
cla(h.ax);  hold(h.ax, 'on')
plot(h.ax, t, I, 'b', 'LineWidth', 2)
plot(h.ax, t, J, 'k--', 'LineWidth', 1)
plot(h.ax, day, bed, 'ko')
axis(h.ax, [0 20 0 500]);  xlabel(h.ax, 'day');  ylabel(h.ax, 'boys')
rms = sqrt(mean((interp1(t, I, day) - bed).^2));
title(h.ax, sprintf('R0 = %.2f, peak %.0f, or %.0f with fewer contacts, miss %.1f', ...
  v(1)/v(2), max(I), max(J), rms))
end

function fitschool(h)
[day, bed] = schooldata();  s = get(h.slider(3), 'Value');
now = [get(h.slider(1), 'Value'), get(h.slider(2), 'Value')];
[beta, gamma] = fit_sir(day, bed, [763 - s, s, 0], now);
set(h.slider(1), 'Value', min(beta, 4))
set(h.slider(2), 'Value', min(max(gamma, 0.05), 1.5))
redraw(h)
end
