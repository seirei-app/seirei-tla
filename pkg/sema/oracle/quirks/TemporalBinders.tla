---- MODULE TemporalBinders ----
VARIABLE x
A == \EE y : [][y' = x]_y
B == \AA y, z : [](y = z)
====
