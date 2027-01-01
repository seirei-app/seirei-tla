---- MODULE RootBeforeItsModule ----
I == INSTANCE Later
---- MODULE Later ----
A == 1
====
B == I!A
====
