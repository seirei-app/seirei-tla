---- MODULE RootPrimeInLet ----
VARIABLE x
Op(a) == LET next == a'
             both == next'
         IN next
====
