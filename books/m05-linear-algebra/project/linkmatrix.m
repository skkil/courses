function S = linkmatrix(from, to, n)
% LINKMATRIX  link j goes from page from(j) to page to(j); each column of S adds to 1
S = zeros(n);
for j = 1:numel(from)
  S(to(j), from(j)) = 1;
end
for p = 1:n
  if sum(S(:,p)) == 0,  S(:,p) = 1;  end    % no way out: jump to any page
  S(:,p) = S(:,p)/sum(S(:,p));
end
end
