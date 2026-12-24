function [out, bow] = simbridge(what, m, more)
% SIMBRIDGE  a made-up bridge of 46 sticks with fixed, hidden faults
% F = simbridge('pull', k): pull (N) that breaks the glued pair k = 1..6
% M = simbridge('press', L, k): greatest load (kg) of test stick k = 1..6, pressed
%     between two boards, with the free length L (mm)
% [state, bow] = simbridge('load', m): a word on the bridge with m kg in the bucket
%     and how far (mm) the bars 9 of the front and the rear truss bow sideways
% simbridge('load', m, [9 8]): the same, but the bars 9 and 8 are doubled in both trusses
if nargin < 3, more = []; end
if strcmp(what, 'pull')
  F = [412 355 468 390 301 437];  out = F(m);
elseif strcmp(what, 'press')
  t = [2.02 1.93 2.07 1.98 1.90 2.04];  E = [11.9 11.2 12.3 11.0 11.6 10.7]*1e3;
  a = [0.35 0.60 0.25 0.50 0.45 0.30];  e = [1.01 0.98 1.00 1.02 0.99 0.98];
  P = column(E(more), 60, 10*t(more), 10*t(more)^3/12, t(more)/2, m, 1, a(more)*m/100);
  out = round(10*e(more)*P/9.81)/10;
else
  k = 1:23;                                          % every stick is a little different
  t = [2 + 0.09*sin(2.4*k + 1); 2 + 0.09*sin(3.7*k + 2)];
  E = [11.4 + 0.9*sin(5.1*k); 11.4 + 0.9*sin(4.3*k + 1)]*1e3;
  a = [0.45 + 0.2*sin(1.9*k); 0.45 + 0.2*sin(2.9*k + 1)];
  n = ones(1, 23);  n(more) = 2;                     % doubled bars
  share = [0.53 0.47]; use = zeros(2, 23);
  s = 1/sqrt(3);  d = s/2*[-1 1 -1 1 -1 1 1 -1 1 -1 1 -1];      % forces for W = 1
  N1 = s*[1 3 5 5 3 1, -2 -4 -6 -4 -2]/4;  N1 = [N1 d];
  for j = 1:2
    N = 2*share(j)*9.81*m*N1;                        % front and rear truss
    for i = k
      T = n(i)*t(j,i);  I = 10*T^3/12;
      [P, Pcr] = column(E(j,i), 60, 10*T, I, T/2, 100, 0.85, a(j,i));
      use(j,i) = max(-N(i)/P, N(i)/390);
      if i == 9, bow(j) = a(j,i)*(-N(i))/(Pcr + N(i)); end
    end
  end
  [u, j] = max(use(:));  names = {'front', 'rear'};
  if u < 1
    out = 'holds';  bow = round(10*bow + [0.2 -0.2]*sin(3*m))/10;
  else
    i = ceil(j/2);  bow = [NaN NaN];  how = 'buckles';
    if N1(i) > 0, how = 'tears'; end
    out = sprintf('bar %d of the %s truss %s', i, names{j - 2*(i-1)}, how);
  end
end
end
