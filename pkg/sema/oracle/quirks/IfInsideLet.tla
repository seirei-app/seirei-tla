---- MODULE IfInsideLet ----
A(x) == LET y == x IN IF y = x THEN LET z == y IN z ELSE x
====
