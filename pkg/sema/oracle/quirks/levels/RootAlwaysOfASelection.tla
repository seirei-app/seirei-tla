---- MODULE RootAlwaysOfASelection ----
VARIABLE x
Box == [x' = 1]_x /\ TRUE
Good == [][x' = 1]_x
Bad == [](
  Box!1)
====
