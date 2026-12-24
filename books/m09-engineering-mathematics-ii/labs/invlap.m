function f = invlap(Y, t)
% INVLAP  inverse Laplace transform at the times t > 0, from 32 values of Y each
N = 32;  th = pi*(-N+1:2:N-1)/N;
z = N*(0.1309 - 0.1194*th.^2 + 0.25i*th);   % a parabola around the negative axis
dz = N*(-0.2388*th + 0.25i);
f = arrayfun(@(t) real(sum(exp(z).*Y(z/t).*dz)/(1i*N*t)), t);
end
