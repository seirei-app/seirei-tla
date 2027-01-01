---- MODULE RootSelectedLevels ----
EXTENDS Naturals
VARIABLES x, y
Act(a) == /\ \E i \in {a} : x' = i + y
          /\ LET D(b) == b' = a
                 E == D(y)
             IN D(x) /\ E
Body == Act(1)!1
Bound == Act(x)!1!(y)
LetBody == Act(y)!2!1
LetName == Act(1)!2!D(x)
LetNone == Act(y)!2!E
Param == Act(y')!1!1
Apply(F(_), a) == F(a)
UnusedD(p) == LET D == p' IN TRUE /\ p
Free == UnusedD(x')!1!2
Lab(a) == lab :: a' = 1
Lab2 == Lab(x)!lab
AtArg(F(_, _)) == F(1, x)
AsArg == AtArg(Act!2!D)
====
