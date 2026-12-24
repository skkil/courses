function [reading, state] = simcrane(a, psi, m, cable, ballast)
% SIMCRANE  a made-up crane to measure if you have no real one (cm, degrees, kg)
% [reading, state] = simcrane(a, psi, m, cable, ballast)
%   reach a, swing angle psi, load m, ballast (0 if left out) at (-20, 0)
%   cable that holds the luggage scale: 1 boom cable, 2 stay at y > 0, 3 stay at y < 0
%   reading: what the scale shows, in kg.  state: what you see
% simcrane('scale', m): the scale with a known mass m hanging from it
% simcrane('string', m): length in mm of 1000 mm of the string that carries m
% Don't read on before you have measured.
g = 9.81;  EA = 3000;  show = @(N) round(100*(1.03*N/g + 0.03))/100;
if ischar(a)
  if strcmp(a, 'scale'),  reading = show(psi*g);
  else,  reading = round(2000*(1 + psi*g/EA))/2;  end
  state = 'hangs';  return
end
if nargin < 5,  ballast = 0;  end
h = 49.6;  b = 45.3;  A = [-20.2 15.7; -20.2 -16.4];        % not quite as planned
u = [cosd(psi) sind(psi)];  W = (m + 0.045/2 + 0.02)*g;     % boom, part of the scale
z0 = sqrt(b^2 - a^2);  Lc0 = sqrt(a^2 + (h - z0)^2);  Ls0 = sqrt(h^2 + sum(A.^2, 2));
N = [0; 0; 0];                                              % cable, two stays
for k = 1:60                                                % lengths, places, forces
  L = [Lc0; Ls0].*(1 + max(N, 0)/EA);
  t = A\((h^2 + sum(A.^2, 2) - L(2:3).^2)/2);  T = [t' sqrt(h^2 - t'*t)];
  c = (b^2 + h^2 - L(1)^2)/2;  p = T(1:2)*u';  q = hypot(p, T(3));
  w = atan2(T(3), p) - acos(c/(b*q));  E = b*[cos(w)*u sin(w)];
  s = [-E'/b, (T - E)'/norm(T - E), [-u(2); u(1); 0]]\[0; 0; W];         % at the tip
  S = [A zeros(2, 1)] - [T; T];
  f = [-T'/h, S(1,:)'/L(2), S(2,:)'/L(3)]\(-(E - T)'/norm(T - E)*s(2) + [0; 0; 0.12*g]);
  N = (N + [s(2); f(2); f(3)])/2;
end
M = [m + 0.0425, 0.12, 1.23, ballast];  X = [E(1:2); 0 0; -5.2 0; -20 0];   % tipping
R = M*X/sum(M);  tips = R(1) > 13.1 || abs(R(2)) > 18;
state = 'holds';  reading = show(max(N(cable), 0)) + 0.01*(mod(round(10*a + 7*psi + 40*m), 3) - 1);
if N(2) <= 0,  state = 'stay 2 is slack, the mast falls';  end
if N(3) <= 0,  state = 'stay 3 is slack, the mast falls';  end
if tips,  state = 'the crane tips';  end
if ~strcmp(state, 'holds'),  reading = NaN;  end
end
