% spread.m  Step 4: ten sets of parts within 5 percent, three knob settings
addpath('../labs')
K = load('parts5.txt');  X = [1 .5 .5; 1 0 1; .25 .75 .5];
f = logspace(2, 4, 41);  db = @(h) 20*log10(abs(h));
for s = 1:3
  h0 = db(gain(tone(X(s,:)), 3, f));
  for m = 1:10, d(m) = max(abs(db(gain(tone(X(s,:), K(m,:)), 3, f)) - h0)); end
  [parts, names] = tone(X(s,:));  g = zeros(14, 41);
  for n = 1:14                                  % one part at a time, 1 percent up
    k = ones(1, 14);  k(n) = 1.01;  g(n,:) = db(gain(tone(X(s,:), k), 3, f)) - h0;
  end
  [w, j] = max(5*sum(abs(g)));  [u, n] = max(max(abs(g), [], 2));
  for q = 1:2                                   % all parts off, upward or downward
    k = 1 + (3 - 2*q)*0.05*sign(g(:,j))';  w(q) = max(abs(db(gain(tone(X(s,:), k), 3, f)) - h0));
  end
  fprintf('setting %d: largest gaps %s dB\n', s, sprintf('%.2f ', d))
  fprintf('  worst case %.2f dB near %.0f Hz, most sensitive part %s (%.2f dB per percent)\n', ...
    max(w), f(j), names{n}, u)
end
