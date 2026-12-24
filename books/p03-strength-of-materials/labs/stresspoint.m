function r = stresspoint(v, Y, St, Sc)
% STRESSPOINT  a state of plane stress v = [sx sy txy], seen from all cuts
% r.s1 >= r.s2: principal stresses.  r.theta: degrees from x to the normal of cut 1
% r.tmax: greatest shear stress of all cuts.  r.mises: von Mises stress
% Y: yield stress, for the safety factors r.nT (Tresca) and r.nM (von Mises)
% St, Sc: strength in tension and in compression, for r.nB (brittle, Mohr)
[Q, D] = eig([v(1) v(3); v(3) v(2)]);
[r.s1, k] = max(diag(D));  r.s2 = min(diag(D));
r.theta = atan(Q(2,k)/Q(1,k))*180/pi;
p = [r.s1 r.s2 0];  r.tmax = (max(p) - min(p))/2;   % 0: the free surface
r.mises = sqrt(r.s1^2 - r.s1*r.s2 + r.s2^2);
if nargin > 1, r.nT = Y/(2*r.tmax);  r.nM = Y/r.mises;  end
if nargin > 3, r.nB = 1/(max(p)/St - min(p)/Sc);  end
end
