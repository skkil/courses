% ch01_ruler.m  A ruler on two scales, computed and measured (cm and g)
D = load('ch01_ruler.txt');                      % load at x, left and right reading
A = act([4 0; 24 0], [0 1; 0 1]);                % two forces upward
for k = 1:size(D, 1)
  p = sum(act([15 0; D(k,1) 0], [0 -30; 0 -200]), 2);          % ruler and load
  f(k,:) = reactions(A, p)';
end
fprintf('largest error %.1f g\n', max(max(abs(f - D(:,2:3)))))
plot(D(:,1), D(:,2:3), 'o', D(:,1), f, '-')
A = act([0 0; 1 0; 2 0], [0 1; 0 1; 0 1]);       % a plate on three parallel bars
[f, free, spare] = reactions(A, [5; -100; -100]);          % and a push to the side
fprintf('rank %d, free motion %g %g %g\n', rank(A), abs(free))
