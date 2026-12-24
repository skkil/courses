function y = mysin(x)
% sine by adding, multiplying and dividing; works for lists
k = round(x/pi);  r = x - k*pi;          % now abs(r) <= pi/2
y = 0;  term = r;
for j = 1:8                              % powers 1, 3, 5, ..., 15
  y = y + term;  term = -term.*r.^2/((2*j)*(2*j + 1));
end
y = y.*(1 - 2*mod(k, 2));                % minus for odd k
end
