# Demo: convert / check

A small connected university graph with 5 nodes and 5 edges.
Some elements fit their type, others miss it because of exactly **one** label or property.

## Schema

```
CREATE GRAPH TYPE university STRICT {
  (student : Student {name STRING, OPTIONAL semester INT}),
  (course  : Course {title STRING, ects FLOAT}),
  (:student)-[enrolledIn : EnrolledIn {since DATE}]->(:course),
  (:student)-[knows : Knows]->(:student)
}
```

Property keys are strings, as produced by the converter.

## Expected typing

### Nodes

| ID   | Element | Labels / properties          | Type      | Reason                              |
|------|---------|------------------------------|-----------|-------------------------------------|
| `n6` | Anna    | Student, name, semester      | `student` |                                     |
| `n0` | Ben     | Student, name                | `student` | OPTIONAL `semester` may be missing  |
| `n1` | Clara   | Student, **Tutor**, name     | –         | extra label `Tutor`                 |
| `n2` | Logic   | Course, title, ects `6.0`    | `course`  |                                     |
| `n3` | DB      | Course, title, ects **`6`**  | –         | `ects` is int, not float            |

### Edges

| Endpoints  | Edge                                       | Type         | Reason                  |
|------------|--------------------------------------------|--------------|-------------------------|
| `n6 -> n2` | Anna -EnrolledIn{since}-> Logic            | `enrolledIn` |                         |
| `n0 -> n2` | Ben -EnrolledIn{since, **grade**}-> Logic  | –            | extra property `grade`  |
| `n6 -> n3` | Anna -EnrolledIn{since}-> DB               | –            | target is no `course`   |
| `n6 -> n0` | Anna -Knows-> Ben                          | `knows`      |                         |
| `n6 -> n1` | Anna -Knows-> Clara                        | –            | target is no `student`  |

```cypher
  MATCH (n) OPTIONAL MATCH (n)-[r]->(m) RETURN n, r, m


  MATCH (n) RETURN labels(n) AS labels, properties(n) AS props
  MATCH (a)-[r]->(b)
  RETURN a.name AS from, type(r) AS type, properties(r) AS props,
       coalesce(b.name, b.title) AS to

  MATCH (a)-[r]->(b) RETURN a, r, b
```