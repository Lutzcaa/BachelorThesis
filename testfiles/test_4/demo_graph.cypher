// =======================================================================================
// Demo graph for the converter (convert / check)
// A small connected university graph: 5 nodes, 5 edges.
// Some elements fit their type, others miss it because of exactly one label or property.
// Run on an EMPTY test database (optional clean-up first: MATCH (n) DETACH DELETE n)
// =======================================================================================

// ---------- nodes ----------
CREATE (anna:Student {name: "Anna", semester: 3})          // student: OK
CREATE (ben:Student {name: "Ben"})                         // student: OK (semester is OPTIONAL)
CREATE (clara:Student:Tutor {name: "Clara"})               // none: extra label Tutor
CREATE (logic:Course {title: "Logic", ects: 6.0})          // course: OK
CREATE (db:Course {title: "Databases", ects: 6})           // none: ects is INTEGER, not FLOAT

// ---------- edges ----------
CREATE (anna)-[:EnrolledIn {since: date("2026-10-01")}]->(logic)          // enrolledIn: OK
CREATE (ben)-[:EnrolledIn {since: date("2026-10-01"), grade: 1}]->(logic) // none: extra property grade
CREATE (anna)-[:EnrolledIn {since: date("2026-10-01")}]->(db)             // none: target db is no course
CREATE (anna)-[:Knows]->(ben)                                             // knows: OK
CREATE (anna)-[:Knows]->(clara)                                           // none: target clara is no student

