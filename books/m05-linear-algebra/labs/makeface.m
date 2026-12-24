% makeface.m  calculates our test photo from formulas and saves it as face.png (600 rows, 400 columns)
[X, Y] = meshgrid(linspace(-1, 1, 400), linspace(1.25, -1.75, 600));
soft = @(d, w) 1./(1 + exp(min(max(d/w, -50), 50)));          % 1 inside (d < 0), 0 outside
oval = @(cx, cy, a, b) (sqrt(((X-cx)/a).^2 + ((Y-cy)/b).^2) - 1)*min(a, b);
bump = @(cx, cy, w, h) exp(-((X-cx)/w).^2 - ((Y-cy)/h).^2);
paint = @(P, mask, tone) P.*(1 - mask) + tone.*mask;

P = 0.62 + 0.10*X - 0.05*Y;                                   % a wall with a window
frame = soft(max(abs(X+0.72) - 0.22, abs(Y-0.72) - 0.38), 0.008);
P = paint(P, frame, 0.92);
P = paint(P, frame.*soft(min(abs(X+0.72), abs(Y-0.72)) - 0.012, 0.006), 0.45);

hair = 0.20 + 0.05*sin(55*X + 9*sin(2.2*Y) + 6*Y) + 0.04*sin(90*X - 7*Y);
P = paint(P, soft(oval(0.02, 0.22, 0.66, 0.84), 0.012).*soft(-(Y+0.62), 0.05), hair);
sweater = 0.42 + 0.09*sign(sin(38*(Y + 0.35*X.^2)));
P = paint(P, soft(oval(0, -1.62, 0.92, 0.80), 0.012), sweater);
P = paint(P, soft(max(abs(X) - 0.22, abs(Y+0.75) - 0.27), 0.012), 0.52);

r2 = (X/0.50).^2 + ((Y-0.02)/0.70).^2;                        % the head as a surface Z, lit from the left
Z = 0.55*sqrt(max(1.14 - r2, 0.01)) + 0.16*bump(0, -0.06, 0.075, 0.20) + 0.05*bump(0, -0.14, 0.12, 0.06);
Z = Z - 0.07*(bump(-0.2, 0.12, 0.13, 0.08) + bump(0.2, 0.12, 0.13, 0.08));
Z = Z + 0.05*(bump(-0.24, -0.16, 0.13, 0.12) + bump(0.24, -0.16, 0.13, 0.12)) + 0.05*bump(0, -0.53, 0.14, 0.09);
[Zx, Zy] = gradient(Z, 2/399, -3/599);
light = (0.38*Zx - 0.36*Zy + 0.80)./sqrt(1 + Zx.^2 + Zy.^2);
head = soft((sqrt(r2) - 1)*0.5, 0.012);
P = paint(P, head, 0.16 + 0.72*min(max(light, 0), 1));
P = paint(P, head.*soft(-(Y - 0.40 - 0.16*(X+0.25).^2 - 0.05*sin(9*X)), 0.02), hair + 0.02);

for s = [-1 1]                                                % eyes, brows, nostrils
  eyeball = soft(oval(s*0.2, 0.10, 0.105, 0.048), 0.006);
  P = paint(P, eyeball, 0.90);
  P = paint(P, eyeball.*soft(oval(s*0.2 + 0.012, 0.10, 0.045, 0.045), 0.005), 0.25);
  P = paint(P, eyeball.*soft(oval(s*0.2 + 0.012, 0.10, 0.020, 0.020), 0.004), 0.03);
  P = paint(P, soft(oval(s*0.2 - 0.002, 0.118, 0.007, 0.007), 0.003), 0.98);
  P = paint(P, 0.75*soft(abs(Y - 0.148 + 2.2*(X-s*0.2).^2) - 0.007, 0.004).*soft(abs(X-s*0.2) - 0.11, 0.012), 0.12);
  P = paint(P, 0.85*soft(abs(Y - 0.245 + 1.4*(X-s*0.2).^2) - 0.017, 0.007).*soft(abs(X-s*0.21) - 0.13, 0.012), 0.16);
  P = paint(P, 0.7*soft(oval(s*0.052, -0.205, 0.026, 0.013), 0.007), 0.12);
end
P = paint(P, 0.65*soft(oval(0, -0.365, 0.165, 0.052), 0.010), 0.36);      % the mouth
P = paint(P, 0.85*soft(abs(Y + 0.375 - 0.55*X.^2) - 0.006, 0.005).*soft(abs(X) - 0.17, 0.012), 0.08);

[C, R] = meshgrid(1:400, 1:600);                              % a little grain, as in every real photo
grain = mod(sin(12.9898*C + 78.233*R)*43758.5453, 1) + mod(sin(39.346*C + 11.135*R)*24634.6345, 1) - 1;
imwrite(uint8(255*min(max(P + 0.03*grain, 0), 1)), 'face.png')
