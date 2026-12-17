% ========================================================================================
% Test: nodes (and edges with abstract keyword). 
% "No element is typed by an abstract type directly; it can only be inherited."
% ----------------------------------------------------------------------------------------
% CREATE GRAPH TYPE testAbstract STRICT {
%   ABSTRACT (salaried {salary INT}),
%   (person: Person {name STRING}),
%   (employee: person & salaried & Employee)
% }
% ========================================================================================

% ABSTRACT (salaried {salary INT};

nodeType(salaried).
abstract(salaried). % marks this type as abstract
root(salaried, s0).
    and(s0). child(s0, s1).
        atom(s1, prop("salary", int)).

%   (person: Person {name STRING});

nodeType(person).
root(person, p0).
    and(p0). child(p0, p1; p0, p2).
        atom(p1, label("Person")).
        atom(p2, prop("name",string)).

%   (employee: person & salaried & Employee)

nodeType(employee).
root(employee, em0).
    and(em0). child(em0, em1; em0, em2; em0, em3).
        ref(em1, "person").
        ref(em2, "salaried").
        atom(em3, label("Employee")).

% ========================================================================================
% Data
% ----------------------------------------------------------------------------------------
% (a1: Person {name string}) -> conf(a1, person)
% (a2: Person Employee, {name string, salary int}) -> conf(a2, employee)
% (a3: {salary int}) -> no typing since salaried is abstract
% ========================================================================================

node(a1). label(a1, "Person"). val(a1, "name", string).
node(a2). label(a2, "Person"). label(a2, "Employee"). val(a2, "name", string). val(a2, "salary", int).
node(a3). val(a3, "salary", int).

