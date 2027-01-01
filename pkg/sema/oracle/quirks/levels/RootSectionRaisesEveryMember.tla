---- MODULE RootSectionRaisesEveryMember ----
VARIABLE x
RECURSIVE A, B
A == 1
Between == 2
B == IF TRUE THEN x ELSE A
====
