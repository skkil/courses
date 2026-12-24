% ch01_root.m  Find sqrt(2) by taking means
format long
x = 1;
x = (x + 2/x)/2;  fprintf('%.12f  error %.4e\n', x, abs(x - sqrt(2)))
x = (x + 2/x)/2;  fprintf('%.12f  error %.4e\n', x, abs(x - sqrt(2)))
x = (x + 2/x)/2;  fprintf('%.12f  error %.4e\n', x, abs(x - sqrt(2)))
x = (x + 2/x)/2;  fprintf('%.12f  error %.4e\n', x, abs(x - sqrt(2)))
