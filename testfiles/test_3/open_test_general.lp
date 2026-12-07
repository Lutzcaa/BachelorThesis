% ========================================================================================
% Test: nodes and edges can have open labels and properties. So they can have additional labels and
% properties, which are not defined by the type
% ----------------------------------------------------------------------------------------
% CREATE GRAPH TYPE testOpenGeneral STRICT {
%   (openPerson : Person OPEN {name STRING}),
%   (company    : Company {name STRING, OPEN}),
%   (:openPerson)-[knows : Knows {OPEN} ]->(:company),
%   (:company)-[likes : Likes OPEN]->(:company)
% }
% ========================================================================================

% (openPerson : Person OPEN {name STRING})

nodeType(openPerson).
root(openPerson, op0).
    and(op0). child(op0, op1; op0, op2; op0, op3).
        atom(op1, label("Person")).
        atom(op2, labelopen).
        atom(op3, prop(name, string)).

% (company    : Company {name STRING, OPEN}),

nodeType(company).
root(company, co0).
    and(co0). child(co0, co1; co0, co2; co0, co3).
        atom(co1, label("Company")).
        atom(co2, prop(name, string)).
        atom(co3, propopen).

%   (:openPerson)-[knows : Knows {OPEN}]->(:company),

edgeType(knows).
root(knows, kn0).
    and(kn0). child(kn0, kn1; kn0, kn2; kn0, kn3; kn0, kn4).
        ref(kn1, openPerson, src).
        atom(kn2, pos(edge, label("Knows"))).
        atom(kn3, pos(edge, propopen)).
        ref(kn4, company, tgt).

% (:company)-[likes : Likes OPEN]->(:company)

edgeType(likes).
root(likes, li0).
    and(li0). child(li0, li1; li0, li2; li0, li3; li0, li4).
        ref(li1, company, src).
        atom(li2, pos(edge, label("Likes"))).
        atom(li3, pos(edge, labelopen)).
        ref(li4, company, tgt).

% ========================================================================================
% Data
% Element	Daten	Erwartet	prüft
% o1	Person, Manager, name	openPerson	OPEN-Labels bei Nodes
% o2	Person, name, age	nichts	Properties bei openPerson sind geschlossen
% c1	Company, name	company	
% c2	Company, name, vat	company	OPEN-Properties bei Nodes
% c3	Company, Partner, name	nichts	Labels bei company sind geschlossen
% k1	o1 → c1, Knows	knows	Extra-Label an src (Kopie von openPerson)
% k2	o1 → c2, Knows	knows	Extra-Property an tgt (Kopie von company)
% k3	o1 → c3, Knows	nichts	tgt ist keine company
% k4	o1 → c1, Knows, weight	knows	Properties von knows offen
% k5	c1 → c2, Likes, Super	likes	OPEN-Label direkt an der Kante
% k6	c1 → c2, Likes, weight	nichts	Properties von likes sind geschlossen
% ========================================================================================

node(o1). label(o1, "Person"). label(o1, "Manager"). val(o1, name, string).
node(o2). label(o2, "Person"). val(o2, name, string). val(o2, age, int).

node(c1). label(c1, "Company"). val(c1, name, string).
node(c2). label(c2, "Company"). val(c2, name, string). val(c2, vat, string).
node(c3). label(c3, "Company"). label(c3, "Partner"). val(c3, name, string).

edge(k1). src(k1, o1). tgt(k1, c1). label(k1, "Knows"). 
edge(k2). src(k2, o1). tgt(k2, c2). label(k2, "Knows"). 
edge(k3). src(k3, o1). tgt(k3, c3). label(k3, "Knows"). 
edge(k4). src(k4, o1). tgt(k4, c1). label(k4, "Knows"). val(k4, weight, int).

edge(l1). src(l1, c1). tgt(l1, c2). label(l1, "Likes"). label(l1, "Super").
edge(l2). src(l2, c1). tgt(l2, c2). label(l2, "Likes"). val(l2, weight, int).