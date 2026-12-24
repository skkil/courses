function [L, wait] = exactqueue(a, b)
% Arrival probability a and service probability b per second, a < b:
% mean number present, mean wait in the line (seconds).
  L = a*(1 - a)/(b - a);
  wait = a*(1 - b)/(b*(b - a));
end
