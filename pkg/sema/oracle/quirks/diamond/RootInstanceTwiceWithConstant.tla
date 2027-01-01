---- MODULE RootInstanceTwiceWithConstant ----
M == 1
INSTANCE Base WITH N <- M, x <- M
INSTANCE Base WITH N <- M, x <- M
A == Op(1)
====
