---- MODULE RootLabelLevels ----
VARIABLE x
Op(a) == \A i \in {a} : lab(i) :: (i' = a /\ in :: x)
Box == [](lab :: [x' = 1]_x)
Use == Op(1)!lab(x)
====
