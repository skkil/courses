function [T, X] = proofs()
% PROOFS  ten correct proofs in T and five false ones in X
P = 'P';  Q = 'Q';  R = 'R';
no = @(a) {'not', a};     an = @(a, b) {'and', a, b};
o  = @(a, b) {'or', a, b};  im = @(a, b) {'imp', a, b};

T{1} = {P,        'assume', []                       % P => P
        im(P, P), 'imp+',   [1 1]};

H = an(im(P, Q), im(Q, R));                          % transitivity
T{2} = {H,                'assume', []
        P,                'assume', []
        im(P, Q),         'and-',   1
        im(Q, R),         'and-',   1
        Q,                'mp',     [3 2]
        R,                'mp',     [4 5]
        im(P, R),         'imp+',   [2 6]
        im(H, im(P, R)),  'imp+',   [1 7]};

A = im(P, Q);  B = im(no(Q), no(P));                 % contrapositive, both directions
T{3} = {A,        'assume', []
        no(Q),    'assume', []
        P,        'assume', []
        Q,        'mp',     [1 3]
        no(P),    'contra', [3 4 2]
        B,        'imp+',   [2 5]
        im(A, B), 'imp+',   [1 6]};
T{4} = {B,         'assume', []
        P,         'assume', []
        no(Q),     'assume', []
        no(P),     'mp',     [1 3]
        no(no(Q)), 'contra', [3 2 4]
        Q,         'dn',     5
        A,         'imp+',   [2 6]
        im(B, A),  'imp+',   [1 7]};

H = an(o(P, Q), no(P));                              % one of two cases is excluded
T{5} = {H,         'assume', []
        o(P, Q),   'and-',   1
        no(P),     'and-',   1
        P,         'assume', []
        no(Q),     'assume', []
        no(no(Q)), 'contra', [5 4 3]
        Q,         'dn',     6
        im(P, Q),  'imp+',   [4 7]
        Q,         'assume', []
        im(Q, Q),  'imp+',   [9 9]
        Q,         'or-',    [2 8 10]
        im(H, Q),  'imp+',   [1 11]};

H = no(o(P, Q));  C = an(no(P), no(Q));              % De Morgan's laws
T{6} = {H,        'assume', []
        P,        'assume', []
        o(P, Q),  'or+',    2
        no(P),    'contra', [2 3 1]
        Q,        'assume', []
        o(P, Q),  'or+',    5
        no(Q),    'contra', [5 6 1]
        C,        'and+',   [4 7]
        im(H, C), 'imp+',   [1 8]};
H = no(an(P, Q));  C = o(no(P), no(Q));
T{7} = {H,         'assume', []
        no(C),     'assume', []
        P,         'assume', []
        Q,         'assume', []
        an(P, Q),  'and+',   [3 4]
        no(Q),     'contra', [4 5 1]
        C,         'or+',    6
        no(P),     'contra', [3 7 2]
        C,         'or+',    8
        no(no(C)), 'contra', [2 9 2]
        C,         'dn',     10
        im(H, C),  'imp+',   [1 11]};

C = o(P, no(P));                                     % P or not P
T{8} = {no(C),     'assume', []
        P,         'assume', []
        C,         'or+',    2
        no(P),     'contra', [2 3 1]
        C,         'or+',    4
        no(no(C)), 'contra', [1 5 1]
        C,         'dn',     6};

H = an(P, o(Q, R));  C = o(an(P, Q), an(P, R));      % a distributive law
T{9} = {H,        'assume', []
        P,        'and-',   1
        o(Q, R),  'and-',   1
        Q,        'assume', []
        an(P, Q), 'and+',   [2 4]
        C,        'or+',    5
        im(Q, C), 'imp+',   [4 6]
        R,        'assume', []
        an(P, R), 'and+',   [2 8]
        C,        'or+',    9
        im(R, C), 'imp+',   [8 10]
        C,        'or-',    [3 7 11]
        im(H, C), 'imp+',   [1 12]};

H = im(P, Q);  C = o(no(P), Q);                      % an implication as an "or"
T{10} = {H,         'assume', []
         no(C),     'assume', []
         P,         'assume', []
         Q,         'mp',     [1 3]
         C,         'or+',    4
         no(P),     'contra', [3 5 2]
         C,         'or+',    6
         no(no(C)), 'contra', [2 7 2]
         C,         'dn',     8
         im(H, C),  'imp+',   [1 9]};

X{1} = {im(P, Q), 'given', []                        % late => waived, waived. So late?
        Q,        'given', []
        P,        'mp',    [1 2]};
X{2} = {P,        'and-', 2                           % in a circle
        an(P, P), 'and+', [1 1]};
X{3} = {P,       'assume', []                        % the assumption stays open
        o(P, Q), 'or+',    1};
H = no(an(P, Q));  C = an(no(P), no(Q));             % a wrong De Morgan law
X{4} = {H,        'assume', []
        P,        'assume', []
        Q,        'assume', []
        an(P, Q), 'and+',   [2 3]
        no(P),    'contra', [2 4 1]
        no(Q),    'contra', [3 4 1]
        C,        'and+',   [5 6]
        im(H, C), 'imp+',   [1 7]};
X{5} = {o(P, Q),        'assume', []                 % one of the two cases is missing
        P,              'assume', []
        im(P, P),       'imp+',   [2 2]
        P,              'or-',    [1 3 3]
        im(o(P, Q), P), 'imp+',   [1 4]};
end
