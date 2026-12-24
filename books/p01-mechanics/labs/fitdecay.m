function [f, Q, df, dQ] = fitdecay(t, a, f0)
% FITDECAY  fit C + exp(-g*t)*(A*cos(w*t) + B*sin(w*t)) to a record a(t)
% f0: rough frequency in Hz.  f, Q: fit; df, dQ: uncertainties
w = 2*pi*f0;  g = 0.05*w;  dw = w/50;  dg = g/5;
B = @(w, g) [exp(-g*t).*cos(w*t), exp(-g*t).*sin(w*t), 1 + 0*t];
S = @(w, g) sum((a - B(w, g)*(B(w, g)\a)).^2);   % best A, B, C by "\"
for k = 1:12                                     % a finer and finer grid
  for i = -5:5,  for j = -5:5,  E(i+6, j+6) = S(w + i*dw, g + j*dg);  end,  end
  [~, n] = min(E(:));  j = ceil(n/11);  i = n - 11*(j - 1);
  w = w + (i - 6)*dw;  g = g + (j - 6)*dg;  dw = dw/2;  dg = dg/2;
end
s2 = S(w, g)/(numel(t) - 5);  h = 1e-3*w;        % noise of one reading, squared
sw = sqrt(2*s2*h^2/(S(w+h, g) + S(w-h, g) - 2*S(w, g)));
sg = sqrt(2*s2*h^2/(S(w, g+h) + S(w, g-h) - 2*S(w, g)));
f = w/(2*pi);  df = sw/(2*pi);  Q = w/(2*g);  dQ = Q*sg/g;
end
