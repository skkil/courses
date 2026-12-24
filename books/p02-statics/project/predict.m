% predict.m  Steps 1 and 2: forces, slack cable and tipping load before any test
addpath('../labs')
for c = [30 30 20 38 30; 0 0 0 0 25; 1 2 1.5 1 1.5]
  N = crane(c(1), c(2), c(3));
  fprintf('a = %d, psi = %2d, m = %.1f kg: N/g =%7.3f%7.3f%7.3f%7.3f%7.3f\n', c, N/9.81)
end
Lc = hypot(30, 50 - sqrt(45^2 - 30^2));  Ls = sqrt(50^2 + 20^2 + 16^2);
fprintf('by hand for 1 kg: cable %.3f, stay %.3f\n', Lc/50, 30/50*Ls/40)
for psi = 0:0.1:60                            % swing until the first cable is slack
  [N, note] = crane(30, psi, 1);  if ~strcmp(note, 'holds'),  break,  end
end
fprintf('%.1f degrees: %s\n', psi, note)
for a = [20 30 40],  fprintf('reach %d: tips at %.2f kg, with ballast %.2f kg\n', ...
    a, tipload(a, 0, 0), tipload(a, 0, 1)),  end
fprintf('reach 30, swung by 38 degrees: %.2f kg\n', tipload(30, 38, 0))
