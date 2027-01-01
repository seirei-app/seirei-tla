---- MODULE PartsBetween ----
\* Parts without a name between the root and Parts, with paths of its own.
VARIABLE v
INSTANCE Parts WITH u <- v
Path == Inside!1
Path2 == Labeled!lab
====
