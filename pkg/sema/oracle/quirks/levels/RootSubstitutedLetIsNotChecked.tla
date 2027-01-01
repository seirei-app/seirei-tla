---- MODULE RootSubstitutedLetIsNotChecked ----
VARIABLE x
I == INSTANCE LetWithAlways WITH C <- (x' = 1)
====
