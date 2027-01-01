---- MODULE PartsOfPartsOuter ----
Keep(a) == a
CONSTANT C, F(_)
VARIABLE v
I == INSTANCE PartsOfParts WITH u <- ENABLED v
====
