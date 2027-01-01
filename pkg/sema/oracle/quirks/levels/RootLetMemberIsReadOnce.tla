---- MODULE RootLetMemberIsReadOnce ----
VARIABLE x
RECURSIVE R(_)
R(a) == LET D == R(1)' IN IF a = 0 THEN x' ELSE 1
====
