function c = chain(P)
% A finite Markov chain with transition matrix P (rows add to 1).
  n = size(P, 1);  I = eye(n);
  R = (I + (P > 0))^(n-1) > 0;                  % j can be reached from i
  [~, ~, c.class] = unique(double(R & R'), 'rows');   % same number: same class
  c.closed = ~any(R & ~R', 2);                  % closed: no way out
  e = sort(abs(eig(P)), 'descend');
  c.rate = e(2);                                % size of the second eigenvalue
  if numel(unique(c.class(c.closed))) == 1
    c.v = ones(1, n)/(P - I + ones(n));         % stationary law
  end
  if all(R(:))
    c.hit = zeros(n);                           % mean time from i to j
    for j = 1:n
      k = [1:j-1, j+1:n];  c.hit(k, j) = (I(k,k) - P(k,k))\ones(n-1, 1);
    end
  end
end
