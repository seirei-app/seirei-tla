---- MODULE RootValueArgumentTooHighAlone ----
---- MODULE Inner ----
CONSTANTS F(_), C
Op == F(C)
====
G(a) == {a}
I ==
  INSTANCE Inner
    WITH F <- G,
         C <- []TRUE
====
