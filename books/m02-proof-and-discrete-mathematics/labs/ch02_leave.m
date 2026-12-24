% ch02_leave.m  List the fractions, then build a number that isn't there
for n = 1:15, [p, q] = frac(n);  fprintf('%d/%d  ', p, q), end
D = zeros(20, 20);                  % D(n,k) is decimal k of number n
for n = 1:20
  [r, q] = frac(2*n);               % the fractions below 1
  for k = 1:20                      % long division
    D(n, k) = floor(10*r/q);  r = mod(10*r, q);
  end
end
d = diag(D)';                       % decimal n of number n
new = 5 - (d == 5);                 % 5, but 4 where d is 5
fprintf('\ndiagonal     '),   fprintf('%d', d)
fprintf('\nnew number 0.'), fprintf('%d', new), fprintf('\n')
