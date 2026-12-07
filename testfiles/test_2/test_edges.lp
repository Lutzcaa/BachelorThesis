% ========================================================================================
% Test: edges with positioned endpoint references and edge-type inheritance
% ----------------------------------------------------------------------------------------
% CREATE GRAPH TYPE testEdges STRICT {
%   (person   : Person {name STRING, OPTIONAL birthday DATE}),
%   (company  : Company {name STRING, vat STRING}),
%   (customer : Customer & (person | company) {id INT}),
%   (employee : person & Employee {salary INT}),
%
%   (:person)-[worksAt : WorksAt {since DATE}]->(:company),
%   (:customer)-[buys : Buys {amount INT}]->(:company),
%   (:person)-[friend : Friend {since DATE}]->(:person),
%   (:employee)-[buddy : friend & Buddy]->(:employee)
% }
% ========================================================================================

% ---------------------------------- node types ------------------------------------------

% person = Person {name STRING, OPTIONAL birthday DATE}
nodeType(person).
root(person, p0).
    and(p0). child(p0, p1; p0, p2; p0, p3).
        atom(p1, label("Person")).
        atom(p2, prop(name, string)).
        or(p3). child(p3, p4; p3, p5).
            atom(p4, prop(birthday, date)).
            atom(p5, blank).

% company = Company {name STRING, vat STRING}
nodeType(company).
root(company, c0).
    and(c0). child(c0, c1; c0, c2; c0, c3).
        atom(c1, label("Company")).
        atom(c2, prop(name, string)).
        atom(c3, prop(vat, string)).

% customer = Customer & (person | company) {id INT}
nodeType(customer).
root(customer, k0).
    and(k0). child(k0, k1; k0, k2; k0, k3).
        atom(k1, label("Customer")).
        or(k2). child(k2, k4; k2, k5).
            ref(k4, person).
            ref(k5, company).
        atom(k3, prop(id, int)).

% ABSTRACT salaried = {salary INT}

nodeType(salaried).
abstract(salaried).
root(salaried, s0).
    and(s0). child(s0, s1).
        atom(s1, prop(salary, int)).

% employee = person & Employee & salaried
nodeType(employee).
root(employee, em0).
    and(em0). child(em0, em1; em0, em2; em0, em3).
        ref(em1, person).
        atom(em2, label("Employee")).
        ref(em3, salaried).

% ---------------------------------- edge types ------------------------------------------
% ref(N, T, P): positioned reference, node type T is copied at position P (src / tgt)
% ref(N, T):    plain reference, here: inheritance from another edge type

% (:person)-[worksAt : WorksAt {since DATE}]->(:company)
edgeType(worksAt).
root(worksAt, w0).
    and(w0). child(w0, w1; w0, w2; w0, w3; w0, w4).
        ref(w1, person, src).
        atom(w2, pos(edge, label("WorksAt"))).
        atom(w3, pos(edge, prop(since, date))).
        ref(w4, company, tgt).

% (:customer)-[buys : Buys {amount INT}]->(:company)
edgeType(buys).
root(buys, b0).
    and(b0). child(b0, b1; b0, b2; b0, b3; b0, b4).
        ref(b1, customer, src).
        atom(b2, pos(edge, label("Buys"))).
        atom(b3, pos(edge, prop(amount, int))).
        ref(b4, company, tgt).

% (:person)-[friend : Friend {since DATE}]->(:person)
edgeType(friend).
root(friend, fr0).
    and(fr0). child(fr0, fr1; fr0, fr2; fr0, fr3; fr0, fr4).
        ref(fr1, person, src).
        atom(fr2, pos(edge, label("Friend"))).
        atom(fr3, pos(edge, prop(since, date))).
        ref(fr4, person, tgt).

% (:employee)-[buddy : friend & Buddy]->(:employee)
edgeType(buddy).
root(buddy, bu0).
    and(bu0). child(bu0, bu1; bu0, bu2; bu0, bu3; bu0, bu4).
        ref(bu1, employee, src).
        ref(bu2, friend).
        atom(bu3, pos(edge, label("Buddy"))).
        ref(bu4, employee, tgt).

% ---------------------------------- nodes -----------------------------------------------

node(u1). label(u1, "Person"). val(u1, name, string).                          % person
node(u2). label(u2, "Company"). val(u2, name, string). val(u2, vat, string).   % company
node(u3). label(u3, "Person"). val(u3, name, string). val(u3, birthday, date). % person
node(u4). label(u4, "Person"). val(u4, name, string). val(u4, x, int).         % none (extra x)
node(u5). label(u5, "Person"). label(u5, "Customer").
          val(u5, name, string). val(u5, id, int).                             % customer
node(u6). label(u6, "Person"). label(u6, "Employee").
          val(u6, name, string). val(u6, salary, int).                         % employee
node(u7). label(u7, "Person"). label(u7, "Employee").
          val(u7, name, string). val(u7, salary, int). val(u7, birthday, date). % employee

% ---------------------------------- edges -----------------------------------------------

% worksAt
edge(e1). src(e1, u1). tgt(e1, u2). label(e1, "WorksAt"). val(e1, since, date).
edge(e2). src(e2, u3). tgt(e2, u2). label(e2, "WorksAt"). val(e2, since, date).
edge(e3). src(e3, u4). tgt(e3, u2). label(e3, "WorksAt"). val(e3, since, date).
edge(e4). src(e4, u1). tgt(e4, u3). label(e4, "WorksAt"). val(e4, since, date).
edge(e5). src(e5, u1). tgt(e5, u2). label(e5, "WorksAt"). val(e5, since, date).
          val(e5, x, int).

% buys
edge(e6). src(e6, u5). tgt(e6, u2). label(e6, "Buys"). val(e6, amount, int).
edge(e7). src(e7, u1). tgt(e7, u2). label(e7, "Buys"). val(e7, amount, int).

% friend / buddy
edge(e8).  src(e8, u1).  tgt(e8, u3).  label(e8, "Friend").  val(e8, since, date).
edge(e9).  src(e9, u6).  tgt(e9, u7).  label(e9, "Friend").  label(e9, "Buddy").
           val(e9, since, date).
edge(e10). src(e10, u6). tgt(e10, u7). label(e10, "Friend"). val(e10, since, date).
edge(e11). src(e11, u6). tgt(e11, u1). label(e11, "Friend"). label(e11, "Buddy").
           val(e11, since, date).

% ---------------------------------- expected typing -------------------------------------
% conf(u1,person)  conf(u3,person)  conf(u2,company)  conf(u5,customer)
% conf(u6,employee) conf(u7,employee)
% conf(e1,worksAt)   src person, tgt company
% conf(e2,worksAt)   src person with OPTIONAL birthday
%                    e3: none   src u4 has extra property x
%                    e4: none   tgt u3 is a person, not a company
%                    e5: none   edge has extra property x
% conf(e6,buys)      src customer via the person branch
%                    e7: none   src u1 is not a customer
% conf(e8,friend)
% conf(e9,buddy)     inheritance: needs Friend, Buddy, since and employee endpoints
%                    e10: none  label Buddy missing; endpoints are not plain persons
%                    e11: none  tgt u1 is not an employee
