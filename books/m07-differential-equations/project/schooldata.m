function [day, bed] = schooldata()
% SCHOOLDATA  influenza in a boarding school in England, 763 boys
% boys in bed on each day, from January 22 (day 0) to February 4, 1978
% read from a graph in the British Medical Journal, March 4, 1978, p. 587
day = 0:13;
bed = [3 8 26 76 225 298 258 233 189 128 68 29 14 4];
end
