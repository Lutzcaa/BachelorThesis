% (:student)-[enrolledIn : EnrolledIn {since DATE}]->(:course)
edgeType(enrolledIn).
root(enrolledIn, en0).
    and(en0). child(en0, en1; en0, en2; en0, en3; en0, en4).
        ref(en1, student, src).
        atom(en2, pos(edge, label("EnrolledIn"))).
        atom(en3, pos(edge, prop("since", date))).
        ref(en4, course, tgt).