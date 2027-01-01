---- MODULE RootSelectedInstanceLevels ----
VARIABLE x
I(a) == INSTANCE Shifts WITH v <- a
Op == I(x)!Two!1
Op2 == I(1)!Later(x)!1
Op3 == I(x)!Two!2!1
Act == <<I(x)!Box, I(x)!Two!1>>
Let(p) == LET J == INSTANCE Shifts WITH v <- p IN J!Two /\ p = 1
Sel(q) == Let(q)!1
SelTwo == Let(x)!1!1
====
