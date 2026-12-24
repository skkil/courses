function [H, line] = bodelines(K, n, z, p, f)
% BODELINES  H = K (jf)^n (1+jf/z1)... / ((1+jf/p1)...) at f, all in Hz
% line: the plot of straight lines in dB. No corners: z = [] or p = []
H = K*(1i*f).^n;  line = 20*log10(abs(H));
for c = z, H = H.*(1 + 1i*f/c);  line = line + 20*log10(max(1, f/c)); end
for c = p, H = H./(1 + 1i*f/c);  line = line - 20*log10(max(1, f/c)); end
end
