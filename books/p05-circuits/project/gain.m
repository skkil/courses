function H = gain(parts, out, f)
% GAIN  voltage of the node out at each frequency f in Hz, for a source of 1 V
H = zeros(size(f));
for m = 1:numel(f)
  v = nodesolve(parts, 2*pi*f(m));  H(m) = v(out);
end
end
