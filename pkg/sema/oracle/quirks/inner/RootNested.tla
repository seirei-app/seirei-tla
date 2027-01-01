---- MODULE RootNested ----
---- MODULE One ----
---- MODULE Two ----
X == 1
====
T == INSTANCE Two
Y == T!X
====
O == INSTANCE One
Z == O!T!X
W == O!Y
====
