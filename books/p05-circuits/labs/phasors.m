function phasors(parts, w)
% PHASORS  a table of all voltages, currents and mean powers, and a drawing
[v, i, p] = nodesolve(parts, w);  v = [0; v];  hold on
fprintf('part    volts  degrees       mA  degrees  mean mW\n')
for k = 1:size(parts, 1)
  u = 0;  if i(k) ~= 0, u = 2*p(k)/conj(i(k)); end      % since p = u*conj(i)/2
  P = 1e3*real(p(k));  if abs(P) < 1e-9, P = 0; end     % no -0.0000
  fprintf('%-4s %8.4f %8.2f %8.4f %8.2f %8.4f\n', parts{k,2}, ...
    abs(u), angle(u)*180/pi, 1e3*abs(i(k)), angle(i(k))*180/pi, P)
  plot([0 real(u)], [0 imag(u)], 'o-');  text(real(u), imag(u), parts{k,2})
end
axis equal;  fprintf('all parts together: %.4f mW\n', abs(1e3*real(sum(p))))
end
