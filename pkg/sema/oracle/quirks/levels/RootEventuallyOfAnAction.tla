---- MODULE RootEventuallyOfAnAction ----
VARIABLE x
Op == <>(IF x = 1
  THEN x' = 1 ELSE FALSE)
====
