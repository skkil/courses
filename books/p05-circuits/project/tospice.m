function [f, H] = tospice(parts, out, real)
% TOSPICE  writes the parts list as a netlist, runs ngspice, returns the curve
% real = 0: an ideal amplifier (gain 1e9).  real = 1: the one in opamp.lib
fid = fopen('tone.cir', 'w');  fprintf(fid, '* tone control, written by tospice.m\n');
if real, fprintf(fid, '.include opamp.lib\n'); end
for k = 1:size(parts, 1)
  [t, name, a, b, z] = parts{k,:};
  name = [t '_' name];            % in ngspice the first letter is the type
  switch t
    case 'V', fprintf(fid, '%s %d %d AC %.10g\n', name, a, b, z);
    case 'O'
      if real, fprintf(fid, 'X_%s %d %d %d opamp\n', name, b, z, a);
      else, fprintf(fid, 'E_%s %d 0 %d %d 1e9\n', name, a, b, z); end
    otherwise, fprintf(fid, '%s %d %d %.10g\n', name, a, b, z);
  end
end
fprintf(fid, '.ac dec 20 10 40k\n.control\nrun\nset wr_singlescale\n');
fprintf(fid, 'set numdgt=10\nwrdata tone.txt v(%d)\nquit\n.endc\n.end\n', out);
fclose(fid);
[err, msg] = system('ngspice -b tone.cir 2>&1');
if err, error('tospice:run', msg), end
T = load('tone.txt');  f = T(:,1)';  H = (T(:,2) + 1i*T(:,3))';
end
