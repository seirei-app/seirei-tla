---- MODULE Parts ----
\* Parts that a path can select in an instance. SANY forgets at each LET and each label where equal values can give
\* different results, and then adds what the value of u brings.
VARIABLE u
Inside == <<LET d == u IN <<d, 1>>, 1>>
Called == <<LET d(a) == <<u, a>> IN d(1), 1>>
Passed == <<LET d(a) == <<a>> IN d(u), 1>>
Chained == <<LET d == u e == <<d>> IN <<e>>, 1>>
Nested == <<LET d == u IN <<LET e == d IN <<e>>, d>>, 1>>
Labeled == <<lab :: (LET d == u IN d), 1>>
Deep == <<LET d == u IN <<lab :: <<d>>, 1>>, 1>>
Other == u
Global == <<LET d == Other IN d, 1>>
Whole == LET d == u IN <<d, lab :: <<d, 1>>>>
Binder == \E y \in {1} : LET d == <<u, y>> IN d = d
Recursive == <<LET RECURSIVE f(_) f(n) == IF n = 0 THEN u ELSE f(n) IN f(1), 1>>
Function == <<LET f[n \in {1}] == <<u, n>> IN f[1], 1>>
====
