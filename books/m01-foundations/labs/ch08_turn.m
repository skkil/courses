% ch08_turn.m  A drawing turned by one multiplication, and the roots of unity
z = [0, 4, 4+2i, 2+3.5i, 2i, 4+2i, 2i, 0];   % a house, corner by corner
c = 4;                                       % the corner that stays
w = c + (cos(pi/6) + 1i*sin(pi/6))*(z - c);
figure;  hold on;  axis equal
plot(real(z), imag(z), 'k-');  plot(real(w), imag(w), 'b-')
fprintf('roof top at %.4f + %.4fi\n', real(w(4)), imag(w(4)))
fprintf('distance to the corner: %.4f and %.4f\n', abs(z(4) - c), abs(w(4) - c))
t = 2*pi*(0:11)/12;
r = cos(t) + 1i*sin(t);                      % the roots of z^12 = 1
figure;  plot(real(r), imag(r), 'bo');  axis equal
fprintf('largest |r^12 - 1|: %.1e, |sum|: %.1e\n', max(abs(r.^12 - 1)), abs(sum(r)))
