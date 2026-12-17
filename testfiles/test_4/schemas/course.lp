% (course : Course {title STRING, ects FLOAT})
nodeType(course).
root(course, co0).
    and(co0). child(co0, co1; co0, co2; co0, co3).
        atom(co1, label("Course")).
        atom(co2, prop("title", string)).
        atom(co3, prop("ects", float)).