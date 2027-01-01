---- MODULE RootEventuallyOfASelection ----
VARIABLE x
Angle == <<x' = 1>>_x /\ TRUE
Op == <>(Angle!1)
====
