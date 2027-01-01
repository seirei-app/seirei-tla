---- MODULE RootInstanceForgetsRaisedLevel ----
EXTENDS Naturals
VARIABLE x
INSTANCE SectionNames WITH v <- x
ASSUME Sum(3) = 6
Use == Same([]x)
====
