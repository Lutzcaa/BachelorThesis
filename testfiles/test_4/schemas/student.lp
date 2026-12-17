% (student : Student {name STRING, OPTIONAL semester INT})
nodeType(student).
root(student, st0).
    and(st0). child(st0, st1; st0, st2; st0, st3).
        atom(st1, label("Student")).
        atom(st2, prop("name", string)).
        or(st3). child(st3, st4; st3, st5).
            atom(st4, prop("semester", int)).
            atom(st5, blank).