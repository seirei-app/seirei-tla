---- MODULE RootPartOfInstancePart ----
\* SANY has no path into a part that another path selected in an instance.
VARIABLE x
I == INSTANCE Parts WITH u <- x
Part == I!Inside!1
Further == Part!1!1
====
