function [B, k, share, err] = shrink(A, quality)
% SHRINK  A with the fewest terms, relative error at most (100 - quality) percent
[L, R, k, saved, err] = lowrank(A, 1 - quality/100);
B = L*R';  share = 1 - saved;            % the share of the numbers stored
end
