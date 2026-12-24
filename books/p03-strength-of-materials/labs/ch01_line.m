d = load('ch01_line.txt');  sig = d(:,1)*9.81/(pi/4*0.50^2);   % MPa
for j = 2:3                                       % first and second loading
  strain = d(:,j)/2000;  p = polyfit(sig, strain, 1);   % 2 m of line
  r = strain - polyval(p, sig);
  err = sqrt(sum(r.^2)/(numel(r)-2)/sum((sig - mean(sig)).^2));  % of p(1)
  E = [1 err/p(1)]/p(1)/1000;                     % modulus and its error
  fprintf('loading %d: E = %.2f +- %.2f GPa, strain at zero %.4f\n', j-1, E, p(2))
  plot(100*strain, sig, 'o-'), hold on
end
xlabel('strain (%)'), ylabel('stress (MPa)')
for k = [0 0.8]                                   % solid, then a tube
  [D, m, tau, tw] = shaft(75e3, 1500, 60e6, 1.5, k, 77e9, 7850);
  fprintf('%.1f: %.1f mm, %.2f kg/m, %.0f MPa, %.2f deg\n', k, D*1e3, m, tau/1e6, tw)
end
