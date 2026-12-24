function c = wilson(k, n, level)
% Wilson interval for a share, k successes in n trials. One row for each k
  k = k(:);  z = sqrt(2)*erfinv(level);
  h = z*sqrt(k.*(n - k)/n + z^2/4);
  c = [k + z^2/2 - h, k + z^2/2 + h]/(n + z^2);
end
