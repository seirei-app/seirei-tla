---- MODULE RootConstantThroughInstance ----
CONSTANT N
VARIABLE x
EXTENDED == 1
I == INSTANCE Left
J == INSTANCE Right
A == <<I!L, J!R, I!Op(1), J!Op(1)>>
====
