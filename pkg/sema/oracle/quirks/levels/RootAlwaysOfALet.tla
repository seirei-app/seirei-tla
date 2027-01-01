---- MODULE RootAlwaysOfALet ----
VARIABLE x
Op == [](LET a == x' IN a = 1)
Labelled == [](lab :: x' = 1)
Path == [](Op!1)
====
