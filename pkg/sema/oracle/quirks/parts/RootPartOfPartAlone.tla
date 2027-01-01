---- MODULE RootPartOfPartAlone ----
\* The LET that a path takes along is no step for the next path.
VARIABLE u
Part == <<LET d == u IN <<<<d, 1>>, 2>>, 1>>
PartOf == Part!1
PartOfPart == PartOf!1!1
PartOfPart0(q) == PartOfPart!1
PartOfPart1(q) == PartOfPart!1!1
Flat == <<<<<<u, 1>>, 2>>, 1>>
FlatOf == Flat!1
FlatOfFlat == FlatOf!1!1
FlatOfFlat0(q) == FlatOfFlat!1
====
