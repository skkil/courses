function b = lassofit(X, y, lambda)
% Lasso: smallest value of |y - const - X*b|^2/2 + lambda*sum(|b|), columns brought
% to mean 0 and spread 1 first. One coefficient after the other (soft threshold).
% b(1) is the constant, and b belongs to the columns as you gave them.
  mx = mean(X);  sx = std(X);  Z = (X - mx)./sx;  r = y(:) - mean(y);
  [n, p] = size(X);  c = zeros(p, 1);
  for sweep = 1:10000
    old = c;
    for j = 1:p
      z = Z(:,j)'*r + (n - 1)*c(j);                % what column j can still explain
      new = sign(z)*max(abs(z) - lambda, 0)/(n - 1);
      r = r - Z(:,j)*(new - c(j));  c(j) = new;
    end
    if max(abs(c - old)) < 1e-9, break, end
  end
  c = c./sx';  b = [mean(y) - mx*c; c];
end
