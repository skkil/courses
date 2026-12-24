function [x, steps] = newton(f, df, x)
% NEWTON  solves f(x) = 0 by tangents from the start x; steps holds all guesses
steps = x;  found = false;
for n = 1:50                             % never more than 50 steps
  d = f(x)/df(x);
  x = x - d;
  steps = [steps, x];
  if abs(d) < 1e-10*(1 + abs(x))         % the last step was tiny
    found = abs(f(x)) < 1e-8;            % and f is nearly 0 there
    break
  end
end
if ~found
  warning('newton: no root found from %g', steps(1))
  x = NaN;
end
end
