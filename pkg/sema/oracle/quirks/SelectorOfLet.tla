---- MODULE SelectorOfLet ----
A == LET b == 1 c(d) == <<d, b>> IN <<b, c(2)>>
B == A!1
F == A!1!1
G == A!:!c(3)
====
