% gap.m  Going further: weight and stretch, each alone and both together
addpath('../labs')
EA = 2*9.81/(simcrane('string', 2)/1000 - 1);  fprintf('EA = %.0f N\n', EA)
L0 = [hypot(30, 50 - sqrt(45^2 - 30^2)); [1; 1]*sqrt(50^2 + 20^2 + 16^2)];
for m = [1 2]
  for cable = [1 3]
    q(1) = (simcrane(30, 0, m, cable, 1) - 0.032)/1.03;              % measured
    for k = 1:4                               % plan, weight, stretch, both
      w = m + 0.0425*(k == 2 || k == 4);  N = crane(30, 0, w);
      if k > 2
        for i = 1:20,  X = place(L0.*(1 + N(3:5)/EA), 0);  N = crane(30, 0, w, X);  end
      end
      q(k+1) = N(2 + cable)/9.81;
    end
    fprintf('m = %d, cable %d: measured %.3f  plan %.3f  weight %.3f  stretch %.3f  both %.3f\n', ...
      m, cable, q)
  end
end
