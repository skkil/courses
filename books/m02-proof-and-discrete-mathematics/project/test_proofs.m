% test_proofs.m  the checker on ten correct and five false proofs
[T, X] = proofs();  V = allrows();
for m = 1:10
  [ok, msg] = checkproof(T{m});
  F = T{m}{end,1};                            % the formula of the last line
  fprintf('%2d  %d %d  %s\n', m, ok, all(ftrue(F, V)), fshow(F))
end
for m = 1:5
  [ok, msg] = checkproof(X{m});
  fprintf('false %d: %s\n', m, msg)
end
