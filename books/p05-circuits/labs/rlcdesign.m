function [R, L, z] = rlcdesign(over, ts, C)
% RLCDESIGN  series circuit whose step overshoots by the share over (0.05 for 5%)
% and whose envelope is down to 2% after the time ts, for a chosen capacitor C
z = log(1/over)/sqrt(pi^2 + log(over)^2);     % damping ratio
a = log(50)/ts;                               % decay rate alpha = R/(2L)
L = (z/a)^2/C;  R = 2*a*L;                    % w0 = a/z = 1/sqrt(LC)
end
