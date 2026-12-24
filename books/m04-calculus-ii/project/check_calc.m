% check_calc.m  20 answers, their bounds and their true errors
T = {                                  % name, function, true value
  'sqrt(2)',              @() bsqrt(2),       sqrt(2)
  'sqrt(10)',             @() bsqrt(10),      sqrt(10)
  'sqrt(0.0001)',         @() bsqrt(0.0001),  0.01
  'sqrt(1000000)',        @() bsqrt(1e6),     1000
  'exp(1)',               @() bexp(1),        exp(1)
  'exp(0.3)',             @() bexp(0.3),      exp(0.3)
  'exp(-20)',             @() bexp(-20),      exp(-20)
  'exp(5)',               @() bexp(5),        exp(5)
  'exp(10)',              @() bexp(10),       exp(10)
  'sin(0.3)',             @() bsin(0.3),      sin(0.3)
  'sin(2)',               @() bsin(2),        sin(2)
  'sin(-10)',             @() bsin(-10),      sin(-10)
  'sin(22)',              @() bsin(22),       sin(22)
  'sin(1000)',            @() bsin(1000),     sin(1000)
  'exp(-x^2), 0 to 1',    @() bint(@(x) exp(-x.^2), 0, 1, 12, 1e-9),    sqrt(pi)/2*erf(1)
  'sin x, 0 to pi',       @() bint(@(x) sin(x), 0, pi, 1, 1e-9),       2
  '1/(1 + x^2), 0 to 1',  @() bint(@(x) 1./(1 + x.^2), 0, 1, 24, 1e-9),  pi/4
  'x = cos x',            @() broot(@(x) x - cos(x), @(x) 1 + sin(x), 0, 1, 1, 1e-10),    0.739085133215160642
  'x^3 + x = 3',          @() broot(@(x) x^3 + x - 3, @(x) 3*x^2 + 1, 1, 2, 4, 1e-10),    1.213411662762229634
  'x^2 = 10',             @() broot(@(x) x^2 - 10, @(x) 2*x, 3, 4, 6, 1e-10),             sqrt(10)};
good = 0;  largest = 0;
fprintf('%-20s %18s %9s %9s\n', 'task', 'answer', 'bound', 'error')
for k = 1:size(T, 1)
  [y, e] = T{k,2}();  err = abs(y - T{k,3});
  good = good + (err <= e);  largest = max(largest, e);
  fprintf('%-20s %18.12g %9.1e %9.1e\n', T{k,1}, y, e, err)
end
fprintf('%d of %d errors lie inside their bounds, largest bound %.1e\n', good, size(T, 1), largest)
