% (:student)-[knows : Knows]->(:student)
edgeType(knows).
root(knows, kn0).
    and(kn0). child(kn0, kn1; kn0, kn2; kn0, kn3).
        ref(kn1, student, src).
        atom(kn2, pos(edge, label("Knows"))).
        ref(kn3, student, tgt).