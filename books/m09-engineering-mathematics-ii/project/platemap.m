function T = platemap(r, th)
% PLATEMAP  half-heated disc without loss: 55 degrees above, 5 below, by the map
z = r.*exp(1i*th);
T = 5 + 50/pi*angle(1i*(1 + z)./(1 - z));
end
