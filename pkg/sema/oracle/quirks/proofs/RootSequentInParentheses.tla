---- MODULE RootSequentInParentheses ----
THEOREM S == ASSUME TRUE PROVE TRUE
THEOREM T == TRUE
  BY S, (S)
====
