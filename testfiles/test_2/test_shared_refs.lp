% ========================================================================================
% Test: shared references ("only the first split matters")
% ----------------------------------------------------------------------------------------
% CREATE GRAPH TYPE testShared STRICT {
%   (s0 : A | B | C),
%   (s1 : s0 & s0),          -- 2 copies of s0 (diamond)
%   (s2 : s1 & s1)           -- 4 copies of s0 (diamond of diamonds)
% }
%
% s0 is referenced several times. In the DAG it exists only once, so components
% that reach its or-node on different paths must be allowed to choose differently,
% while components on the same path must choose the same branch.
% ========================================================================================

% s0 = A | B | C
nodeType(s0).
root(s0, s0_0).
    or(s0_0). child(s0_0, s0_1; s0_0, s0_2; s0_0, s0_3).
        atom(s0_1, label("A")).
        atom(s0_2, label("B")).
        atom(s0_3, label("C")).

% s1 = s0 & s0
nodeType(s1).
root(s1, s1_0).
    and(s1_0). child(s1_0, s1_1; s1_0, s1_2).
        ref(s1_1, s0).
        ref(s1_2, s0).

% s2 = s1 & s1
nodeType(s2).
root(s2, s2_0).
    and(s2_0). child(s2_0, s2_1; s2_0, s2_2).
        ref(s2_1, s1).
        ref(s2_2, s1).

% ---------------------------------- nodes -----------------------------------------------

node(n1). label(n1, "A").
node(n2). label(n2, "A"). label(n2, "B").
node(n3). label(n3, "A"). label(n3, "B"). label(n3, "C").
node(n4). label(n4, "D").

% ---------------------------------- expected typing -------------------------------------
% conf(n1,s0) conf(n1,s1) conf(n1,s2)   one label fits every type
% conf(n2,s1) conf(n2,s2)               A and B split at the first &
%                                       n2 is NOT s0: A and B are together at the |
% conf(n3,s2)                           3 labels need at least 3 copies of s0
%                                       n3 is NOT s1: only 2 copies
%                                       n4: none, label D does not occur
