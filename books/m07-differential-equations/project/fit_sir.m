function [beta, gamma, miss] = fit_sir(t, sick, start, guess)
% FIT_SIR  the rates for which the root-mean-square miss of I is smallest
rms = @(q) sqrt(mean((solve_sir(abs(q(1)), abs(q(2)), start, t) - sick(:)).^2));
[q, miss] = fminsearch(rms, guess);
beta = abs(q(1));  gamma = abs(q(2));
end
