function p = updateodds(prior, ratios)
% p(k): probability of A after the first k pieces of evidence
% ratios: P(evidence | A)/P(evidence | not A), pieces independent given each
odds = prior/(1 - prior)*cumprod(ratios);
p = 1./(1 + 1./odds);
