function [Vth, Rth, dV, dR] = fitsource(i, v)
% FITSOURCE  source V_th with R_th in series, from readings v at the currents i
% dV, dR: standard errors (Volume M12, Chapter 1), take 2 of them to be safe
i = i(:);  v = v(:);  n = numel(i);
A = [ones(n, 1), -i];  x = A\v;            % least squares for v = Vth - Rth*i
s2 = sum((v - A*x).^2)/(n - 2);            % mean square of the misfit
C = s2*inv(A'*A);
Vth = x(1);  Rth = x(2);  dV = sqrt(C(1,1));  dR = sqrt(C(2,2));
end
