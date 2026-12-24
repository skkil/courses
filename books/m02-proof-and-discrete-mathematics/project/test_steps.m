% test_steps.m  every single step with these nine formulas: does the checker accept a false one?
V = allrows();
pool = {'P', 'Q', {'not', 'P'}, {'not', {'not', 'P'}}, {'and', 'P', 'Q'}, {'or', 'P', 'Q'}, ...
        {'imp', 'P', 'Q'}, {'imp', 'Q', 'P'}, {'imp', 'P', 'P'}};
rules = {'and-', 'or+', 'dn', 'and+', 'mp', 'imp+', 'or-', 'contra'};
used  = [  1      1      1     2       2     2       3      3];    % lines that the rule uses
tried = 0;  accepted = 0;  wrong = 0;
for q = 1:8
  k = used(q);
  for m = 0:9^k-1
    L = cell(k, 3);                           % k assumptions, chosen by the digits of m
    for i = 1:k
      L(i,:) = {pool{mod(floor(m/9^(i-1)), 9) + 1}, 'assume', []};
    end
    for c = 1:9                               % and each formula as the next line
      [ok, msg, bad, D] = checkproof([L; {pool{c}, rules{q}, 1:k}]);
      tried = tried + 1;
      if bad == 0
        accepted = accepted + 1;  rows = true(16, 1);
        for j = find(D(k+1,:))
          rows = rows & ftrue(L{j,1}, V);     % rows where all that it rests on is true
        end
        wrong = wrong + ~all(ftrue(pool{c}, V(rows,:)));
      end
    end
  end
end
fprintf('%d steps tried, %d accepted, %d of them wrong\n', tried, accepted, wrong)
