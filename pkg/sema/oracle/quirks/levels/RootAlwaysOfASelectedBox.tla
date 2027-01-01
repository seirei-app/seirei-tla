---- MODULE RootAlwaysOfASelectedBox ----
VARIABLE x
I(a) == INSTANCE Shifts WITH v <- a
Good == [][I(x)!Next]_x
Good2 == <<I(x)!Two!1>>
Bad == [](I(x)!Box)
====
