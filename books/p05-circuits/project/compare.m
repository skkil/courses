% compare.m  Step 6: a measured curve against the calculated one
addpath('../labs');  f = tones();  x = [1 0 1];              % the knobs you set
d = levels('knobs.wav') - levels('direct.wav');
h = 20*log10(abs(gain(tone(x), 3, f)));
m = f >= 100 & f <= 10000;  d = d - mean(d(m) - h(m));       % loudness doesn't count
fprintf('largest gap %.2f dB from 100 Hz to 10 kHz\n', max(abs(d(m) - h(m))))
semilogx(f, h, 'b', f, d, 'ko');  xlabel('Hz');  ylabel('dB')
