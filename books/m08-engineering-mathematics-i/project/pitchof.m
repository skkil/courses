function p = pitchof(A, f)
% Pitch in Hz of a tone with the amplitudes A at the frequencies f.
df = f(2);  best = 0;  weight = [1 0.9 0.8 0.7]';
near = @(g) round(g/df) + 1;                          % row of the frequency g
for g = 100*2.^((0:360)/120)                          % 100 to 800 Hz, 120 per octave
    score = sum(weight.*A(near((1:4)*g)));            % the tone and its overtones
    if score > best
        best = score;  p = g;
    end
end
[~, h] = max(A(near((1:4)*p)));                       % its strongest overtone
k = near(h*p) + (-2:2);                               % the top of this peak
[~, j] = max(A(k));  k = k(j);
d = 2*(A(k+1) - A(k-1))/(A(k-1) + 2*A(k) + A(k+1));   % for the Hann window
p = (k - 1 + d)*df/h;
end
