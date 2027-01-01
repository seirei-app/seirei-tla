---- MODULE RootSiblings ----
---- MODULE One ----
X == 1
====
---- MODULE Two ----
EXTENDS One
Y == X
====
INSTANCE Two
Z == X
====
