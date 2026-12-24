% makes our file drops.txt: 32 SIMULATED drops, in the order of a run sheet
rng(3);  sheet = runsheet();  t = helisim(sheet);
fid = fopen('drops.txt', 'w');
fprintf(fid, '%% SIMULATED by helisim.m, no paper was dropped. Columns:\n');
fprintf(fid, '%% L (cm), B (cm), clip, day, copy, time (s), in the order of the drops\n');
fprintf(fid, '%3d %2d %2d %2d %3d %6.2f\n', [sheet, t]');
fclose(fid);
