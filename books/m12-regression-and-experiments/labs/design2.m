function X = design2(k, gen)
% Two-level design for k factors A, B, C, ... with the levels -1 and 1.
% design2(3, {}): all 8 runs. design2(4, {'D=ABC'}): the half with D = ABC.
% Prints a random order of the runs, and which main effects and two-factor
% interactions have the same column, so that nobody can tell them apart.
  b = k - numel(gen);  N = 2^b;  X = zeros(N, k);
  for j = 1:b, X(:,j) = 2*mod(floor((0:N-1)'/2^(j-1)), 2) - 1; end
  for i = 1:numel(gen)
    w = gen{i} - 'A' + 1;  X(:,w(1)) = prod(X(:,w(3:end)), 2);
  end
  M = X;  S = num2cell(char('A' + (0:k-1)));
  for i = 1:k-1
    for j = i+1:k, M = [M X(:,i).*X(:,j)];  S{end+1} = char('A' + [i j] - 1); end
  end
  G = M'*M/N;  done = false(1, numel(S));          % 1: same column, -1: opposite
  for i = 1:numel(S)
    if ~done(i)
      fprintf('%s', S{i})
      for j = find(abs(G(i,:)) > 0.5 & (1:numel(S)) > i)
        if G(i,j) > 0, fprintf(' = %s', S{j}), else, fprintf(' = -%s', S{j}), end
        done(j) = true;
      end
      fprintf('   ')
    end
  end
  fprintf('\norder of the runs:%s\n', sprintf(' %d', randperm(N)))
end
