---- MODULE RootValueTooStrictAlone ----
VARIABLE x
---- MODULE Inner ----
CONSTANT F(_)
Op == F([]TRUE)
====
G(a) == {a}
I ==
  INSTANCE Inner
    WITH F <- G
====
