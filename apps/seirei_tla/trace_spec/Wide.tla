---- MODULE Wide ----
EXTENDS Naturals
CONSTANTS a, N
LOCAL b == 1
VARIABLES g, h
Init == g = a /\ h \in {1}
Next == h < 4 /\ h' = h + b /\ g' = {a, N}
Short == h < 3
====
