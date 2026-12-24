% ch04_sine.m  Test the home-made sine
x = linspace(-10, 10, 1000);
fprintf('largest error on [-10, 10]: %.1e\n', max(abs(mysin(x) - sin(x))))
fprintf('bound by the remainder:     %.1e\n', (pi/2)^17/factorial(17))
