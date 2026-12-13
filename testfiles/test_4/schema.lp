% ========================================================================================
% Schema for the Neo4j export (nodes Anna and Ben)
% ----------------------------------------------------------------------------------------
% CREATE GRAPH TYPE testConverter STRICT {
%   (openPerson : Person OPEN {name STRING}),
%   (person     : Person {name STRING, OPTIONAL age INT})
% }
% ========================================================================================

% (openPerson : Person OPEN {name STRING})
nodeType(openPerson).
root(openPerson, op0).
    and(op0). child(op0, op1; op0, op2; op0, op3).
        atom(op1, label("Person")).
        atom(op2, labelopen).
        atom(op3, prop("name", string)).

% (person : Person {name STRING, OPTIONAL age INT})
nodeType(person).
root(person, pe0).
    and(pe0). child(pe0, pe1; pe0, pe2; pe0, pe3).
        atom(pe1, label("Person")).
        atom(pe2, prop("name", string)).
        or(pe3). child(pe3, pe4; pe3, pe5).
            atom(pe4, prop("age", int)).
            atom(pe5, blank).

% ---------------------------------- expected typing -------------------------------------
% n0 (Anna: Person, Manager, name)   openPerson       extra label Manager is allowed (OPEN)
%                                                     not person: labels are closed
% n1 (Ben: Person, name, age)        person           OPTIONAL age is present
%                                                     not openPerson: properties are closed