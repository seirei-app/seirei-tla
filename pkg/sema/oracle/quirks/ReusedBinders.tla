---- MODULE ReusedBinders ----
A == <<\E b \in {1} : b = 1, {b : b \in {1}}, [b \in {1} |-> b], CHOOSE b \in {1} : b = 1>>
====
