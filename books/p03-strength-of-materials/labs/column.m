function [P, Pcr] = column(E, Y, A, I, c, L, K, a)
% COLUMN  load P at which a crooked column begins to yield, and Euler's load Pcr
% c: distance from the neutral axis to the edge.  L: length.  K: ends (1, 2, 0.7, 0.5)
% a: how far the unloaded column bows to the side (for example L/500)
sE = pi^2*E*I./(A*(K*L).^2);          % Euler's stress
h = a*c*A/I;  b = (Y + (1 + h).*sE)/2;
P = A*(b - sqrt(b.^2 - Y*sE));  Pcr = A*sE;
end
