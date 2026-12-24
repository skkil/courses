function d = check(f, g, a, b)
% Largest difference of f and g at 1000 random points of [a, b]
x = a + (b - a)*rand(1, 1000);
d = max(abs(f(x) - g(x)));
end
