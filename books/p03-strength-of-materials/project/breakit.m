% our solution of Step 5: load the made-up bridge until it breaks
addpath ../labs
m = 0;  state = 'holds';  T = [];
while strcmp(state, 'holds')
  m = m + 0.25;  [state, bow] = simbridge('load', m);  T = [T; m bow];
end
T = T(1:end-1,:);  fprintf('%.2f kg: %s\n', m, state)
fprintf('%5.2f kg  front %.1f  rear %.1f mm\n', T(20:4:end,:)')
for j = 2:3                                           % u = Mcr*(u/m) - a
  for top = [8 9]
    k = T(:,1) >= 5 & T(:,1) <= top;
    p = polyfit(T(k,j)./T(k,1), T(k,j), 1);
    fprintf('truss %d, loads up to %g kg: buckles at %.1f kg\n', j-1, top, p(1))
  end
end
m = 0;  state = 'holds';
while strcmp(state, 'holds'), m = m + 0.25;  state = simbridge('load', m, 9);  end
fprintf('bars 9 doubled: %.2f kg, %s\n', m, state)
