d = load('ipe.txt');                        % h, b, web, flange (mm), mass (kg/m)
[x, V, M] = beamvm(8, [0 6], [8 20], [0 8 10 10]);     % overhang, kN and m
Mmax = max(abs(M))*1e6;  Vmax = max(abs(V))*1e3;       % now N mm and N
fprintf('greatest |M| = %.1f kN m, |V| = %.1f kN\n', Mmax/1e6, Vmax/1e3)
for i = 1:size(d,1)                                    % from light to heavy
  h = d(i,1);  b = d(i,2);  tw = d(i,3);  tf = d(i,4);
  s = layers([b tf 1; tw h/2-tf 1; tw h/2-tf 1; b tf 1]);
  q = s.q(Vmax);  S = s.EI/(h/2);                      % E = 1, so EI is I
  if Mmax/S < 160 && q(2)/tw < 90, break, end          % allowed stresses, MPa
end
fprintf('IPE %d: %.1f kg/m, S = %.0f cm^3, Z/S = %.2f\n', h, d(i,5), S/1000, s.Z/S)
fprintf('sigma = %.0f MPa, tau = %.0f MPa\n', Mmax/S, q(2)/tw)
n = 2e5;  y = ((1:n)' - 0.5)*h/n - h/2;                % slices of the section
w = tw + (b - tw)*(abs(y) > h/2 - tf);  f = -Mmax*y/s.EI.*w*h/n;
fprintf('force %.3f N, moment %.2f kN m\n', abs(sum(f)), -sum(f.*y)/1e6)
