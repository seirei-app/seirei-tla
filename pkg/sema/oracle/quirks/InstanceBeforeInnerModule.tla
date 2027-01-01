---- MODULE InstanceBeforeInnerModule ----
A == LET I == INSTANCE Inner IN 1
---- MODULE Inner ----
====
J == INSTANCE Inner
====
