function [T, a, Trim] = readings()
% READINGS  a SIMULATED experiment (see makereadings.m). Nobody measured these.
% T: nine temperatures at the places of platepoints, errors about 0.3 degrees.
% Trim: rim temperatures at the angles a (degrees) around the jump at 0.
T = [26.2 26.6 36.8 39.2 16.8 14.9 48.7 47.0 8.9];
a = -20:5:20;
Trim = [5.4 5.4 7.7 14.9 29.8 45.8 52.3 53.9 55.0];
end
