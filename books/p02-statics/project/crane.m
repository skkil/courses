function [N, note] = crane(a, psi, m, X)
% CRANE  forces (N) in mast, boom, boom cable, stay at y > 0, stay at y < 0
% reach a (cm), swing angle psi (degrees), load m (kg), tension positive
% X: the five joints, if they aren't where the plan has them
if nargin < 4
  X = [0 0 0; 0 0 50; a*cosd(psi) a*sind(psi) sqrt(45^2 - a^2); -20 16 0; -20 -16 0];
end
B = [1 2; 1 3; 2 3; 2 4; 2 5];  I = eye(3);
S = [ones(3,1) I; 4*ones(3,1) I; 5*ones(3,1) I; 3 -sind(psi) cosd(psi) 0];    % finger
P = zeros(5, 3);  P(3,3) = -9.81*m;
N = truss(X, B, S, P);  note = 'holds';
k = find(N(3:5) < -1e-9);
if ~isempty(k)                               % take the slack cable out, solve again
  note = sprintf('cable %d is slack', k(1));  B(k(1)+2,:) = [];
  M = truss(X, B, S, P);  if any(isnan(M)),  note = [note ', the mast falls'];  end
end
end
