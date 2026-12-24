function [total, area, avg] = maskint(F, mask, dA)
% integral of the table F over the cells of area dA where mask is true
total = sum(F(mask))*dA;
area = sum(mask(:))*dA;
avg = total/area;
end
